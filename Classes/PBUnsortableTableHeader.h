//  PBUnsortableTableHeader.h
//  GitX

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface PBUnsortableTableHeader : NSTableHeaderView
@property (nonatomic, strong, nullable) IBOutlet NSArrayController *controller;

@end

NS_ASSUME_NONNULL_END
