//  PBRepositoryFinder.h
//  GitX

#import <Foundation/Foundation.h>

@interface PBRepositoryFinder : NSObject

+ (NSURL *)fileURLForURL:(NSURL *)inputURL;
+ (NSURL *)workDirForURL:(NSURL *)fileURL;
+ (NSURL *)gitDirForURL:(NSURL *)fileURL;

@end
