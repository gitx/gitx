//  PBQLTextView.m
//  GitX

#import "PBQLTextView.h"
#import "PBGitHistoryController.h"


@implementation PBQLTextView

- (void)keyDown:(NSEvent *)event
{
	if ([[event characters] isEqualToString:@" "]) {
		[controller toggleQLPreviewPanel:self];
		return;
	}

	[super keyDown:event];
}

@end
