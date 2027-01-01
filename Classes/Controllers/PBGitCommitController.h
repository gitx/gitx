//  PBGitCommitController.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBViewController.h"

@class PBGitIndex;

@interface PBGitCommitController : PBViewController

- (IBAction)refresh:(id)sender;
- (IBAction)prepareCommitMessage:(id)sender;
- (IBAction)commit:(id)sender;
- (IBAction)forceCommit:(id)sender;
- (IBAction)signOff:(id)sender;

- (PBGitIndex *)index;

@end
