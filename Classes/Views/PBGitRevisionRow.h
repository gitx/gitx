//  PBGitRevisionRow.h
//  GitX

#import <Cocoa/Cocoa.h>

#import "PBGitHistoryController.h"

NS_ASSUME_NONNULL_BEGIN

@interface PBGitRevisionRow : NSTableRowView

@property (weak, nullable) PBGitHistoryController *controller;

@end

NS_ASSUME_NONNULL_END
