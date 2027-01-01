//  PBWebDiffController.m
//  GitX

#import "PBWebDiffController.h"
#import "PBWebDiffControllerCompatibility.h"

@interface PBWebController (PBWebDiffCompatibility)
- (void)pb_prepareDiff;
- (BOOL)pb_diffFinishedLoading;
@end

@implementation PBWebController (PBWebDiffCompatibility)
- (void)pb_prepareDiff
{
	startFile = @"diff";
}
- (BOOL)pb_diffFinishedLoading
{
	return finishedLoading;
}
@end

void PBWebDiffPrepare(PBWebController *controller)
{
	[controller pb_prepareDiff];
}

BOOL PBWebDiffFinishedLoading(PBWebController *controller)
{
	return [controller pb_diffFinishedLoading];
}

void PBWebDiffObserve(PBWebController *controller, id diffController)
{
	[diffController addObserver:controller
						keyPath:@"diff"
						options:0
						  block:^(MAKVONotification *notification) {
							  PBDiffWindowController *target = notification.target;
							  [(PBWebDiffController *)notification.observer showDiff:target.diff];
						  }];
}

NSString *PBWebDiffCurrentDiff(id diffController)
{
	return [diffController diff];
}

void PBWebDiffCallScript(PBWebController *controller, NSString *method, NSString *argument)
{
	id script = controller.view.windowScriptObject;
	[script callWebScriptMethod:method withArguments:@[ argument ]];
}
