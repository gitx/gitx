//  PBQLTextView.h
//  GitX

#import <Cocoa/Cocoa.h>


@class PBGitHistoryController;


@interface PBQLTextView : NSTextView {
	__weak IBOutlet PBGitHistoryController *controller;
}

@end
