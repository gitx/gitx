//  GitTest_AppDelegate.h
//  GitTest

#import <Cocoa/Cocoa.h>
#import "PBGitRepository.h"

@class PBCloneRepositoryPanel;

@interface ApplicationController : NSObject <NSApplicationDelegate> {
	IBOutlet NSWindow *window;
	IBOutlet id firstResponder;

	PBCloneRepositoryPanel *cloneRepositoryPanel;
	bool started;
}

- (IBAction)openPreferencesWindow:(id)sender;
- (IBAction)changeAppearance:(id)sender;
- (IBAction)showAboutPanel:(id)sender;

- (IBAction)installCliTool:(id)sender;

- (IBAction)showHelp:(id)sender;
- (IBAction)showChangeLog:(id)sender;
- (IBAction)reportAProblem:(id)sender;

- (IBAction)showCloneRepository:(id)sender;
@end
