//  PBEasyFS.h
//  GitX

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface PBEasyFS : NSObject

/// Returns nil if the temporary directory could not be created.
+ (nullable NSString *)tmpDirWithPrefix:(NSString *)path;

@end

NS_ASSUME_NONNULL_END
