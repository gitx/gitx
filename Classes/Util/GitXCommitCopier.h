//  GitXCommitCopier.h
//  GitX

#import <Foundation/Foundation.h>

@class PBGitCommit;

NS_ASSUME_NONNULL_BEGIN

@interface GitXCommitCopier : NSValueTransformer

+ (NSString *)toFullSHA:(NSArray<PBGitCommit *> *)commits;
+ (NSString *)toShortName:(NSArray<PBGitCommit *> *)commits;
+ (NSString *)toSHAAndHeadingString:(NSArray<PBGitCommit *> *)commits;
+ (NSString *)toPatch:(NSArray<PBGitCommit *> *)commits;

+ (void)putStringToPasteboard:(nullable NSString *)string;

@end

NS_ASSUME_NONNULL_END
