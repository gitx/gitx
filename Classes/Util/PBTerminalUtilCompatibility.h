//  PBTerminalUtilCompatibility.h
//  GitX

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

extern NSString *const PBTerminalHandlerTerminal;
extern NSString *const PBTerminalHandleriTerm2;
extern NSString *const PBTerminalHandlerGhostty;

/*
 * Where GitX should put the session it is about to open.
 */
typedef NS_ENUM(NSInteger, PBTerminalSessionPlan) {
	/* Take the window the handler opens for itself as it launches. */
	PBTerminalSessionPlanLaunchedWindow,
	PBTerminalSessionPlanNewTab,
	PBTerminalSessionPlanNewWindow,
};

@interface PBTerminalUtilCompatibility : NSObject

/*
 * Runs the given command in the terminal application the user has chosen,
 * at the given directory.
 */
+ (void)runCommand:(nullable NSString *)command inDirectory:(nullable NSURL *)directory;

/*
 * Bundle identifiers of the terminal applications GitX can drive, in the
 * order they should be offered.
 */
+ (NSArray<NSString *> *)supportedHandlers;

/*
 * Whether the handler is installed on this machine.
 */
+ (BOOL)isHandlerInstalled:(nullable NSString *)bundleIdentifier;

/*
 * Whether the handler is installed and new enough for the scripting interface
 * GitX uses.
 */
+ (BOOL)isHandlerUsable:(nullable NSString *)bundleIdentifier;

/*
 * Why a supported handler cannot be used, or nil when it can. Suitable for a
 * tooltip in the preferences popup.
 */
+ (nullable NSString *)unavailableReasonForHandler:(nullable NSString *)bundleIdentifier;

/*
 * The handler to use for a stored preference, falling back to Terminal for
 * anything GitX cannot drive.
 */
+ (NSString *)handlerForPreference:(nullable NSString *)bundleIdentifier;

/*
 * The shell line GitX writes into a freshly opened session to run a command
 * at a directory.
 */
+ (NSString *)shellLineForCommand:(nullable NSString *)command inDirectory:(nullable NSURL *)directory;

@end

typedef NS_ENUM(NSInteger, PBTerminalHandlerKind) {
	PBTerminalHandlerKindTerminal,
	PBTerminalHandlerKindITerm2,
	PBTerminalHandlerKindGhostty,
};

PBTerminalHandlerKind PBTerminalSelectedHandler(void);
BOOL PBTerminalRunITerm2(PBTerminalUtilCompatibility *util, id _Nullable command, id _Nullable directory);
BOOL PBTerminalRunGhostty(PBTerminalUtilCompatibility *util, id _Nullable command, id _Nullable directory);
BOOL PBTerminalRunTerminal(PBTerminalUtilCompatibility *util, id _Nullable command, id _Nullable directory);

NS_ASSUME_NONNULL_END
