//  PBCommitMessageView.m
//  GitX

#import "PBCommitMessageView.h"

#import "PBGitRepository.h"

void PBCommitMessageViewObservePreferences(NSView *view)
{
	[[NSUserDefaults standardUserDefaults] addObserver:view
											   keyPath:@[ @"PBCommitMessageViewHasVerticalLine",
														  @"PBCommitMessageViewVerticalLineLength",
														  @"PBCommitMessageViewVerticalBodyLineLength" ]
											   options:NSKeyValueObservingOptionNew
												 block:^(MAKVONotification *notification) {
													 [view setNeedsDisplay:YES];
												 }];
}

@implementation PBCommitMessageView (DragCompatibility)

- (BOOL)performDragOperation:(id<NSDraggingInfo>)sender
{
	NSPasteboard *pboard = [sender draggingPasteboard];

	NSDictionary *options = @{NSPasteboardURLReadingFileURLsOnlyKey : @YES};
	NSArray<NSURL *> *fileURLs = [pboard readObjectsForClasses:@[ [NSURL class] ] options:options];

	if (fileURLs.count) {
		NSString *baseDir = [self.repository.workingDirectory stringByAppendingString:@"/"];
		if (baseDir) {
			NSMutableArray *relativeNames = [NSMutableArray new];
			for (NSURL *fileURL in fileURLs) {
				NSString *filename = fileURL.path;
				if (!filename)
					continue;

				if ([filename hasPrefix:baseDir]) {
					NSString *relativeName = [filename substringFromIndex:(baseDir.length)];
					if (relativeName.length) {
						[relativeNames addObject:relativeName];
						continue;
					}
				}
				[relativeNames addObject:filename];
			}
			[pboard clearContents];
			[pboard writeObjects:relativeNames];
		}
	}
	return [super performDragOperation:sender];
}

@end
