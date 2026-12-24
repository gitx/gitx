//
//  PBGitCommit.m
//  GitTest
//
//  Created by Pieter de Bie on 13-06-08.
//  Copyright 2008 __MyCompanyName__. All rights reserved.
//

#import "PBGitRepository.h"
#import "PBGitRepository_PBGitBinarySupport.h"
#import "PBGitCommit.h"
#import "PBGitTree.h"
#import "PBGitRef.h"
#import "PBGitDefaults.h"
#import "ObjectiveGit+PBCategories.h"
#import <git2/buffer.h>
#import <git2/commit.h>

NSString *const kGitXCommitType = @"commit";
NSString *const PBGitCommitSignatureStatusDidChangeNotification = @"PBGitCommitSignatureStatusDidChangeNotification";
NSString *const PBGitCommitSignaturesInvalidatedNotification = @"PBGitCommitSignaturesInvalidatedNotification";
static NSString *const PBGitCommitSignatureStatusLoading = @"Loading…";

@interface PBGitCommit ()

@property (nonatomic, weak) PBGitRepository *repository;
@property (nonatomic, strong) GTCommit *gtCommit;
@property (nonatomic, copy) NSArray<GTOID *> *parents;

@property (nonatomic, strong) NSString *patch;
@property (nonatomic, strong) GTOID *oid;
@property (nonatomic, strong) NSString *signatureStatus;
@property (nonatomic, strong, nullable) NSString *signatureDetails;
@property (nonatomic) BOOL signatureStatusLoading;
@property (nonatomic) NSUInteger signatureGeneration;

+ (NSString *)signatureStatusForGitCode:(nullable NSString *)statusCode signaturePresence:(nullable NSNumber *)signaturePresence;
- (nullable NSNumber *)signaturePresence;
- (NSString *)loadSignatureStatus;
- (NSString *)loadSignatureDetails;
- (void)invalidateSignature;
- (void)signaturesInvalidated:(NSNotification *)notification;

@end


@implementation PBGitCommit

+ (NSDateFormatter *)longDateFormatter
{
	static NSDateFormatter *formatter = nil;
	static dispatch_once_t token;
	dispatch_once(&token, ^{
		NSDateFormatter *f = [[NSDateFormatter alloc] init];
		f.dateStyle = NSDateFormatterLongStyle;
		f.timeStyle = NSDateFormatterLongStyle;
		formatter = f;
	});
	return formatter;
}

- (NSDate *)date
{
	return self.gtCommit.commitDate;
	// previous behaviour was equiv. to:  return self.gtCommit.author.time;
}

- (NSString *)dateString
{
	NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
	[formatter setLocalizedDateFormatFromTemplate:@"%Y-%m-%d %H:%M:%S"];
	return [formatter stringFromDate:self.date];
}

- (NSArray *)treeContents
{
	return self.tree.children;
}

- (instancetype)initWithRepository:(PBGitRepository *)repo andCommit:(GTCommit *)gtCommit
{
	self = [super init];
	if (!self) {
		return nil;
	}
	self.repository = repo;
	self.gtCommit = gtCommit;
	[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(signaturesInvalidated:) name:PBGitCommitSignaturesInvalidatedNotification object:repo];

	return self;
}


- (NSArray<GTOID *> *)parents
{
	if (!self->_parents) {
		self.parents = self.gtCommit.parentOIDs;
	}
	return self->_parents;
}

- (NSString *)subject
{
	return self.gtCommit.messageSummary;
}

- (NSString *)message
{
	return self.gtCommit.message;
}

- (NSString *)author
{
	NSString *result = self.gtCommit.author.name;
	return result;
}

- (NSString *)authorEmail
{
	return self.gtCommit.author.email;
}

- (NSString *)authorDate
{
	return [[[self class] longDateFormatter] stringFromDate:self.gtCommit.author.time];
}

- (NSString *)committer
{
	GTSignature *sig = self.gtCommit.committer;
	return sig.name;
}

- (NSString *)committerEmail
{
	return self.gtCommit.committer.email;
}

- (NSString *)committerDate
{
	return [[[self class] longDateFormatter] stringFromDate:self.gtCommit.committer.time];
}

+ (NSString *)signatureStatusForGitCode:(NSString *)statusCode signaturePresence:(NSNumber *)signaturePresence
{
	if (statusCode.length == 1) {
		switch ([statusCode characterAtIndex:0]) {
		case 'G':
			return @"Verified";
		case 'B':
			return @"Invalid";
		case 'U':
			return @"Unknown";
		case 'X':
		case 'Y':
			return @"Expired";
		case 'R':
			return @"Revoked";
		case 'N':
			if (signaturePresence)
				return signaturePresence.boolValue ? @"Signed" : @"Unsigned";
			return @"Cannot verify";
		case 'E':
			return signaturePresence.boolValue ? @"Signed" : @"Cannot verify";
		}
	}

	return signaturePresence.boolValue ? @"Signed" : @"Cannot verify";
}

- (NSNumber *)signaturePresence
{
	const char *signatureFields[] = {"gpgsig", "gpgsig-sha256"};
	git_oid commitOID = *self.gtCommit.OID.git_oid;

	for (size_t index = 0; index < sizeof(signatureFields) / sizeof(signatureFields[0]); index++) {
		git_buf signature = GIT_BUF_INIT;
		git_buf signedData = GIT_BUF_INIT;
		int result = git_commit_extract_signature(&signature,
												  &signedData,
												  self.gtCommit.repository.git_repository,
												  &commitOID,
												  signatureFields[index]);
		git_buf_dispose(&signature);
		git_buf_dispose(&signedData);

		if (result == 0)
			return @YES;
		if (result != GIT_ENOTFOUND) {
			NSLog(@"Could not inspect signature for commit %@: libgit2 error %d", self.SHA, result);
			return nil;
		}
	}

	return @NO;
}

- (NSString *)signatureStatus
{
	if (![NSThread isMainThread]) {
		__block NSString *status;
		dispatch_sync(dispatch_get_main_queue(), ^{
			status = self.signatureStatus;
		});
		return status;
	}

	if (!_signatureStatus && !_signatureStatusLoading) {
		_signatureStatusLoading = YES;
		NSUInteger generation;
		@synchronized(self) {
			generation = _signatureGeneration;
		}
		static NSOperationQueue *queue;
		static dispatch_once_t onceToken;
		dispatch_once(&onceToken, ^{
			queue = [[NSOperationQueue alloc] init];
			queue.maxConcurrentOperationCount = 4;
		});
		[queue addOperationWithBlock:^{
			@synchronized(self) {
				if (generation != self->_signatureGeneration)
					return;
			}
			NSString *status = [self loadSignatureStatus];
			dispatch_async(dispatch_get_main_queue(), ^{
				@synchronized(self) {
					if (generation != self->_signatureGeneration)
						return;
				}
				self.signatureStatus = status;
				[[NSNotificationCenter defaultCenter] postNotificationName:PBGitCommitSignatureStatusDidChangeNotification object:self];
			});
		}];
	}
	return _signatureStatus ?: PBGitCommitSignatureStatusLoading;
}

- (NSString *)loadSignatureStatus
{
	NSError *error = nil;
	NSString *result = [self.repository outputOfTaskWithArguments:@[ @"log", @"-1", @"--no-show-signature", @"--format=%G?", self.SHA ] error:&error];
	if (!result && error)
		PBLogError(error);

	NSString *statusCode = [result stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
	NSNumber *signaturePresence = nil;
	if (![statusCode isEqualToString:@"G"] &&
		![statusCode isEqualToString:@"B"] &&
		![statusCode isEqualToString:@"U"] &&
		![statusCode isEqualToString:@"X"] &&
		![statusCode isEqualToString:@"Y"] &&
		![statusCode isEqualToString:@"R"]) {
		signaturePresence = [self signaturePresence];
	}

	return [[self class] signatureStatusForGitCode:statusCode signaturePresence:signaturePresence];
}

- (NSString *)signatureDetails
{
	NSUInteger generation;
	@synchronized(self) {
		if (_signatureDetails)
			return _signatureDetails;
		generation = _signatureGeneration;
	}

	NSString *details = [self loadSignatureDetails];
	@synchronized(self) {
		if (generation != _signatureGeneration)
			return nil;
		_signatureDetails = details;
		return _signatureDetails;
	}
}

- (NSString *)loadSignatureDetails
{
	NSString *status = self.signatureStatus;
	if ([status isEqualToString:@"Unsigned"] ||
		([status isEqualToString:PBGitCommitSignatureStatusLoading] && [[self signaturePresence] isEqualToNumber:@NO])) {
		return @"No cryptographic signature";
	}

	NSError *error = nil;
	NSString *details = [self.repository outputOfTaskWithArguments:@[ @"verify-commit", self.SHA ] error:&error];
	if (!details.length && error) {
		details = error.userInfo[PBTaskTerminationOutputKey];
	}

	return details.length ? details : @"Signature verification details unavailable";
}

- (void)invalidateSignature
{
	@synchronized(self) {
		_signatureGeneration++;
		_signatureDetails = nil;
	}
	_signatureStatus = nil;
	_signatureStatusLoading = NO;
}

- (void)signaturesInvalidated:(NSNotification *)notification
{
	[self invalidateSignature];
}

- (NSString *)SVNRevision
{
	NSString *result = nil;
	if ([self.repository hasSVNRemote]) {
		// get the git-svn-id from the message
		NSArray *matches = nil;
		NSString *string = self.gtCommit.message;
		NSError *error = nil;
		// Regular expression for pulling out the SVN revision from the git log
		NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"^git-svn-id: .*@(\\d+) .*$" options:NSRegularExpressionAnchorsMatchLines error:&error];

		if (string) {
			matches = [regex matchesInString:string options:0 range:NSMakeRange(0, [string length])];
			for (NSTextCheckingResult *match in matches) {
				NSRange matchRange = [match rangeAtIndex:1];
				NSString *matchString = [string substringWithRange:matchRange];
				result = matchString;
			}
		}
	}
	return result;
}

- (GTOID *)OID
{
	if (!_oid) {
		_oid = self.gtCommit.OID;
	}
	return _oid;
}

- (NSString *)SHA
{
	return self.OID.SHA;
}

- (BOOL)isOnSameBranchAs:(PBGitCommit *)otherCommit
{
	if (!otherCommit)
		return NO;

	if ([self isEqual:otherCommit])
		return YES;

	return [self.repository isOIDOnSameBranch:otherCommit.OID asOID:self.OID];
}

- (BOOL)isOnHeadBranch
{
	return [self isOnSameBranchAs:[self.repository headCommit]];
}

- (BOOL)isEqual:(id)otherCommit
{
	if (self == otherCommit) {
		return YES;
	}
	return NO;
}

- (NSUInteger)hash
{
	return self.OID.hash;
}

- (NSString *)patch
{
	if (self->_patch != nil)
		return _patch;

	NSError *error = nil;
	NSString *p = [self.repository outputOfTaskWithArguments:@[ @"format-patch", @"-1", @"--stdout", self.SHA ] error:&error];
	if (!p) {
		PBLogError(error);
		return nil;
	}

	// Add a GitX identifier to the patch ;)
	self.patch = [[p substringToIndex:[p length] - 1] stringByAppendingString:@"+GitX"];
	return self->_patch;
}

- (PBGitTree *)tree
{
	return [PBGitTree rootForCommit:self];
}

- (void)addRef:(PBGitRef *)ref
{
	if (!self.refs)
		self.refs = [NSMutableArray arrayWithObject:ref];
	else
		[self.refs addObject:ref];
}

- (void)removeRef:(PBGitRef *)ref
{
	if (!self.refs)
		return;

	[self.refs removeObject:ref];
}

- (BOOL)hasRef:(PBGitRef *)ref
{
	if (!self.refs)
		return NO;

	for (PBGitRef *existingRef in self.refs)
		if ([existingRef isEqualToRef:ref])
			return YES;

	return NO;
}

- (NSMutableArray *)refs
{
	return self.repository.refs[self.OID];
}

- (void)setRefs:(NSMutableArray *)refs
{
	self.repository.refs[self.OID] = [NSMutableArray arrayWithArray:refs];
}


+ (BOOL)isSelectorExcludedFromWebScript:(SEL)aSelector
{
	return NO;
}

+ (BOOL)isKeyExcludedFromWebScript:(const char *)name
{
	return NO;
}


#pragma mark <PBGitRefish>

- (NSString *)refishName
{
	return self.SHA;
}

- (NSString *)shortName
{
	return self.gtCommit.shortSHA;
}

- (NSString *)refishType
{
	return kGitXCommitType;
}

@end
