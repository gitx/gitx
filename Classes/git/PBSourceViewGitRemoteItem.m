//  PBSourceViewGitRemoteItem.m
//  GitX

#import "PBSourceViewGitRemoteItem.h"
#import "PBGitRef.h"


@implementation PBSourceViewGitRemoteItem

+ (instancetype)remoteItemWithTitle:(NSString *)title
{
	return [[self alloc] initWithTitle:title revSpecifier:nil];
}

- (NSString *)iconName
{
	return @"RemoteTemplate";
}

- (PBGitRef *)ref
{
	return [PBGitRef refFromString:[kGitXRemoteRefPrefix stringByAppendingString:self.title]];
}

@end
