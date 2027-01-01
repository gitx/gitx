//  PBRepositoryFinder.h
//  GitX

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface PBRepositoryFinder : NSObject

+ (nullable NSURL *)fileURLForURL:(nullable NSURL *)inputURL;
+ (nullable NSURL *)workDirForURL:(nullable NSURL *)fileURL;
+ (nullable NSURL *)gitDirForURL:(nullable NSURL *)fileURL;

@end

NS_ASSUME_NONNULL_END
