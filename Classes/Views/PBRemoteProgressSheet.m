//  PBRemoteProgressSheetController.m
//  GitX

#import "PBRemoteProgressSheet.h"

void PBRemoteProgressSheetSetDescription(NSTextField *field, NSString *description)
{
	[field setStringValue:description];
}

@interface PBRemoteProgressSheet (CompatibilityInitializer)

- (instancetype)initWithTitle:(NSString *)title description:(NSString *)description windowController:(nullable PBGitWindowController *)windowController;

@end

// Keep subclass allocation and the existing asynchronous completion ordering.
@implementation PBRemoteProgressSheet (Compatibility)

+ (instancetype)progressSheetWithTitle:(NSString *)title description:(NSString *)description windowController:(PBGitWindowController *)windowController
{
	return [[self alloc] initWithTitle:title description:description windowController:windowController];
}

+ (instancetype)progressSheetWithTitle:(NSString *)title description:(NSString *)description
{
	return [[self alloc] initWithTitle:title description:description windowController:nil];
}

- (void)beginProgressSheetForBlock:(PBProgressSheetExecutionHandler)executionBlock completionHandler:(void (^)(NSError *))completionHandler
{
	__block NSError *executionError = nil;

	// Dispatch the actual execution block
	dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
		executionError = executionBlock();
		dispatch_async(dispatch_get_main_queue(), ^{
			[self acceptSheet:self];
		});
	});

	// Bring up our progress sheet
	[self beginSheetWithCompletionHandler:^(id sheet, NSModalResponse returnCode) {
		completionHandler(executionError);
	}];
}

@end
