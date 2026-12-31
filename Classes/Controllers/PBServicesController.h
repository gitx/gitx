//  PBServicesController.h
//  GitX

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface PBServicesController : NSObject

- (void)completeSha:(NSPasteboard *)pboard userData:(nullable NSString *)userData error:(NSString *_Nullable __autoreleasing *)error;

@end

NS_ASSUME_NONNULL_END
