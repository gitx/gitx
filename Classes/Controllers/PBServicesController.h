//  PBServicesController.h
//  GitX

#import <Cocoa/Cocoa.h>


@interface PBServicesController : NSObject

- (void)completeSha:(NSPasteboard *)pboard userData:(NSString *)userData error:(NSString **)error;

@end
