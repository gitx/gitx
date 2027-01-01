//
//  PBGitPrefsWindowControllerCompatibility.h
//  GitX
//

#import <Cocoa/Cocoa.h>
#import "DBPrefsWindowController.h"

@class PBGitRepository;

NS_ASSUME_NONNULL_BEGIN

@interface PBGitPrefsWindowControllerCompatibility : DBPrefsWindowController

@property (nonatomic, strong, nullable) PBGitRepository *repository;

@property (readwrite, weak, nullable) IBOutlet NSView *repositoryPrefsView;
@property (readwrite, weak, nullable) IBOutlet NSView *globalPrefsView;

@property (readwrite, weak, nullable) IBOutlet NSTextField *repositoryErrorMessage;
@property (readwrite, weak, nullable) IBOutlet NSTextField *globalErrorMessage;

@property (readwrite, weak, nullable) IBOutlet NSTextField *localUserNameField;
@property (readwrite, weak, nullable) IBOutlet NSTextField *globalUserNameField;
@property (readwrite, weak, nullable) IBOutlet NSTextField *localUserEmailField;
@property (readwrite, weak, nullable) IBOutlet NSTextField *globalUserEmailField;
@property (readwrite, weak, nullable) IBOutlet NSTextField *localCoreEditorField;
@property (readwrite, weak, nullable) IBOutlet NSTextField *globalCoreEditorField;
@property (readwrite, weak, nullable) IBOutlet NSPopUpButton *localAutocrlfPopUp;
@property (readwrite, weak, nullable) IBOutlet NSPopUpButton *globalAutocrlfPopUp;
@property (readwrite, weak, nullable) IBOutlet NSButton *localMergeSummaryCheckbox;
@property (readwrite, weak, nullable) IBOutlet NSButton *globalMergeSummaryCheckbox;
@property (readwrite, weak, nullable) IBOutlet NSTextField *localMergeVerbosityField;
@property (readwrite, weak, nullable) IBOutlet NSTextField *globalMergeVerbosityField;
@property (readwrite, weak, nullable) IBOutlet NSButton *localMergeDiffstatCheckbox;
@property (readwrite, weak, nullable) IBOutlet NSButton *globalMergeDiffstatCheckbox;
@property (readwrite, weak, nullable) IBOutlet NSTextField *localMergeToolField;
@property (readwrite, weak, nullable) IBOutlet NSTextField *globalMergeToolField;
@property (readwrite, weak, nullable) IBOutlet NSTextField *localDiffToolField;
@property (readwrite, weak, nullable) IBOutlet NSTextField *globalDiffToolField;
@property (readwrite, weak, nullable) IBOutlet NSTextField *localDiffOptsField;
@property (readwrite, weak, nullable) IBOutlet NSTextField *globalDiffOptsField;
@property (readwrite, weak, nullable) IBOutlet NSButton *localPullRebaseCheckbox;
@property (readwrite, weak, nullable) IBOutlet NSButton *globalPullRebaseCheckbox;
@property (readwrite, weak, nullable) IBOutlet NSButton *localFetchPruneCheckbox;
@property (readwrite, weak, nullable) IBOutlet NSButton *globalFetchPruneCheckbox;
@property (readwrite, weak, nullable) IBOutlet NSTextField *localDefaultBranchField;
@property (readwrite, weak, nullable) IBOutlet NSTextField *globalDefaultBranchField;
@property (readwrite, weak, nullable) IBOutlet NSButton *localGpgSignCheckbox;
@property (readwrite, weak, nullable) IBOutlet NSButton *globalGpgSignCheckbox;
@property (readwrite, weak, nullable) IBOutlet NSTextField *localSigningKeyField;
@property (readwrite, weak, nullable) IBOutlet NSTextField *globalSigningKeyField;

- (void)loadValues;
- (IBAction)save:(nullable id)sender;

@end

BOOL PBGitPrefsConfigStringsEqual(id left, id right);

NS_ASSUME_NONNULL_END
