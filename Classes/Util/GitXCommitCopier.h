//  GitXCommitCopier.h
//  GitX

#import <Foundation/Foundation.h>

@class PBGitCommit;


@interface GitXCommitCopier : NSValueTransformer

+ (NSString *_Nonnull)toFullSHA:(NSArray<PBGitCommit *> *_Nonnull)commits;
+ (NSString *_Nonnull)toShortName:(NSArray<PBGitCommit *> *_Nonnull)commits;
+ (NSString *_Nonnull)toSHAAndHeadingString:(NSArray<PBGitCommit *> *_Nonnull)commits;
+ (NSString *_Nonnull)toPatch:(NSArray<PBGitCommit *> *_Nonnull)commits;

+ (void)putStringToPasteboard:(NSString *_Nullable)string;

@end
