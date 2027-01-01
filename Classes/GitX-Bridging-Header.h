//
//  GitX-Bridging-Header.h
//  GitX
//
//  Exposes Objective-C headers to Swift.
//
//  RULE: only add a header here when a Swift file actually needs to reference
//  the type/symbol.  Do NOT bulk-import everything — it breaks archive builds.
//  External/ headers are imported via framework imports only (no bare filenames).
//

// ── System ───────────────────────────────────────────────────────────────────
#import <Cocoa/Cocoa.h>

// ── Add further headers below only when a Swift source file needs them ────────
// PBCommitList.swift needs these:
#import "PBMacros.h"
#import "PBCommitList.h"
#import "PBGitRevisionCell.h"
#import "PBWebHistoryController.h"
#import "PBWebDiffControllerCompatibility.h"
#import "PBHistorySearchController.h"
#import "PBGitHistoryController.h"
#import "PBGitHistoryGrapherDelegate.h"
#import "PBGitCommit.h"
#import "PBGitRef.h"
#import "PBGitDefaults.h"
#import "PBGitSidebarController.h"
#import "PBSourceViewItem.h"
// PBGitStash.swift preserves Objective-C nil and exception behavior:
#import "PBGitStashCompatibility.h"
// PBSourceViewGitWorktreeItem.swift needs this:
#import "PBGitWorktree.h"
// PBRepositoryDocumentController.swift needs these:
#import "PBGitBinary.h"
#import "PBGitRepositoryDocumentCompatibility.h"
// PBDiffWindowController.swift needs this:
#import "PBGitRepository.h"
// Preserve Objective-C task, string, and error semantics:
#import "PBGitRepositoryBinaryCompatibility.h"
#import "PBGitXProtocolCompatibility.h"
// PBGraphCellInfo.swift needs this:
#import "PBGitGraphLine.h"
// PBOpenShallowRepositoryErrorRecoveryAttempter.swift needs this:
#import "PBTerminalUtil.h"
// PBAddRemoteSheet.swift needs these:
#import "RJModalRepoSheet.h"
#import "PBGitWindowController.h"
// PBCreateBranchSheet.swift preserves Objective-C reference-type identity:
#import "PBCreateBranchSheetCompatibility.h"
// PBCommitHookFailedSheet.swift needs its Objective-C superclass and controller:
#import "PBGitXMessageSheetCompatibility.h"
#import "PBGitCommitController.h"
#import "OpenRecentControllerCompatibility.h"
#import "PBGitPrefsWindowControllerCompatibility.h"
// Preserve AppKit's Objective-C handling of a nil progress description:
void PBRemoteProgressSheetSetDescription(NSTextField *_Nullable field, NSString *_Nullable description);
// Preserve the existing MAKVONotification observation and lifetime semantics:
void PBCommitMessageViewObservePreferences(NSView *_Nonnull view);
