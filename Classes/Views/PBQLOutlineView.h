//  PBQLOutlineView.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBGitHistoryController.h"

NS_ASSUME_NONNULL_BEGIN

@interface PBQLOutlineView : NSOutlineView

@property (nonatomic, weak, nullable) IBOutlet PBGitHistoryController *controller;

@end

NS_ASSUME_NONNULL_END
