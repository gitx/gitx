//  PBQLOutlineView.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBGitHistoryController.h"

@interface PBQLOutlineView : NSOutlineView {
	__weak IBOutlet PBGitHistoryController *controller;
}

@end
