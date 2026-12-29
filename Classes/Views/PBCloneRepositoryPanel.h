//  PBCloneRepositoryPanel.h
//  GitX

#import <Cocoa/Cocoa.h>


@interface PBCloneRepositoryPanel : NSWindowController {
	NSOpenPanel *browseRepositoryPanel;
	NSOpenPanel *browseDestinationPanel;

	NSString *path;
	BOOL isBare;
}

+ (id)panel;
+ (void)beginCloneRepository:(NSString *)repository toURL:(NSURL *)targetURL isBare:(BOOL)bare;

- (void)showErrorSheet:(NSError *)error;

- (IBAction)closeCloneRepositoryPanel:(id)sender;
- (IBAction)clone:(id)sender;
- (IBAction)browseRepository:(id)sender;
- (IBAction)showHideHiddenFiles:(id)sender;
- (IBAction)browseDestination:(id)sender;

@property (nonatomic, weak) IBOutlet NSTextField *repositoryURL;
@property (nonatomic, weak) IBOutlet NSTextField *destinationPath;
@property (nonatomic, weak) IBOutlet NSTextField *errorMessage;
@property (nonatomic, weak) IBOutlet NSView *repositoryAccessoryView;

@property (assign) BOOL isBare;

@end
