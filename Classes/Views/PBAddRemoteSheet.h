//  PBAddRemoteSheet.h
//  GitX

#import <Cocoa/Cocoa.h>

#import "RJModalRepoSheet.h"

@class PBGitWindowController;

@interface PBAddRemoteSheet : RJModalRepoSheet

+ (void)beginSheetWithWindowController:(PBGitWindowController *)windowController completionHandler:(RJSheetCompletionHandler)handler;

- (IBAction)browseFolders:(id)sender;
- (IBAction)addRemote:(id)sender;
- (IBAction)showHideHiddenFiles:(id)sender;
- (IBAction)cancelOperation:(id)sender;

@property (readwrite, weak) IBOutlet NSTextField *remoteName;
@property (readwrite, weak) IBOutlet NSTextField *remoteURL;
@property (readwrite, weak) IBOutlet NSTextField *errorMessage;

@property (readwrite, strong) NSOpenPanel *browseSheet;
@property (readwrite, strong) IBOutlet NSView *browseAccessoryView;

@end
