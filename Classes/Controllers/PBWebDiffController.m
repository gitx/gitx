//  PBWebDiffController.m
//  GitX

#import "PBWebDiffController.h"


@implementation PBWebDiffController

- (void)awakeFromNib
{
	startFile = @"diff";
	[super awakeFromNib];
	[diffController addObserver:self
						keyPath:@"diff"
						options:0
						  block:^(MAKVONotification *notification) {
							  PBDiffWindowController *target = notification.target;
							  [notification.observer showDiff:target.diff];
						  }];
}

- (void)didLoad
{
	[self showDiff:diffController.diff];
}

- (void)showDiff:(NSString *)diff
{
	if (diff == nil || !finishedLoading)
		return;

	id script = self.view.windowScriptObject;
	if ([diff length] == 0)
		[script callWebScriptMethod:@"setMessage" withArguments:[NSArray arrayWithObject:@"There are no differences"]];
	else
		[script callWebScriptMethod:@"showDiff" withArguments:[NSArray arrayWithObject:diff]];
}

@end
