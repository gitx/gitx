#import "RJModalRepoSheetCompatibility.h"

#import "PBGitRepository.h"
#import "PBGitRepositoryDocument.h"
#import "PBGitWindowController.h"

@interface RJModalRepoSheetCompatibility () {
	BOOL _hasWindowController;
}
@end

@implementation RJModalRepoSheetCompatibility

@dynamic document;

- (instancetype)initWithWindowNibName:(NSString *)windowNibName
{
	return [super initWithWindowNibName:windowNibName];
}

- (instancetype)initWithWindowNibName:(NSString *)windowNibName windowController:(PBGitWindowController *)windowController
{
	NSParameterAssert(windowController != nil);
	self = [super initWithWindowNibName:windowNibName owner:self];
	if (!self) return nil;
	_windowController = windowController;
	_hasWindowController = YES;
	return self;
}

- (PBGitRepositoryDocument *)document
{
	return self.windowController.document;
}

- (PBGitRepository *)repository
{
	return self.document.repository;
}

- (void)pb_presentWithCompletionHandler:(void (^)(NSModalResponse))handler
{
#ifndef NS_BLOCK_ASSERTIONS
	if (_hasWindowController && !self.windowController) {
		[[NSAssertionHandler currentHandler] handleFailureInMethod:@selector(presentSheet)
															object:self
															  file:[NSString stringWithUTF8String:__FILE__]
														lineNumber:__LINE__
													   description:@"-beginSheetWithCompletionHandler: called with nil windowController"];
	}
#endif
	if (_hasWindowController) {
		[self.windowController.window beginSheet:self.window completionHandler:handler];
	} else {
		NSInteger response = [NSApp runModalForWindow:self.window];
		handler(response);
	}
}

- (void)pb_endWithReturnCode:(NSModalResponse)returnCode
{
#ifndef NS_BLOCK_ASSERTIONS
	if (_hasWindowController && !self.windowController) {
		[[NSAssertionHandler currentHandler] handleFailureInMethod:@selector(endSheetWithReturnCode:)
															object:self
															  file:[NSString stringWithUTF8String:__FILE__]
														lineNumber:__LINE__
													   description:@"-endSheetWithReturnCode: called with nil windowController"];
	}
#endif
	if (_hasWindowController) {
		[self.windowController.window endSheet:self.window returnCode:returnCode];
	} else {
		[NSApp endSheet:self.window returnCode:returnCode];
	}
}

@end
