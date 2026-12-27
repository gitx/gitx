// clang-format off
/*
 * Ghostty.h
 */

#import <AppKit/AppKit.h>
#import <ScriptingBridge/ScriptingBridge.h>


@class GhosttyApplication, GhosttyWindow, GhosttyTab, GhosttyTerminal;

// Direction for a new split.
enum GhosttySplitDirection {
	GhosttySplitDirectionRight = 'GSrt' /* Split to the right. */,
	GhosttySplitDirectionLeft = 'GSlf' /* Split to the left. */,
	GhosttySplitDirectionDown = 'GSdn' /* Split downward. */,
	GhosttySplitDirectionUp = 'GSup' /* Split upward. */
};
typedef enum GhosttySplitDirection GhosttySplitDirection;

// Whether an input is pressed or released.
enum GhosttyInputAction {
	GhosttyInputActionPress = 'GIpr' /* Press. */,
	GhosttyInputActionRelease = 'GIrl' /* Release. */
};
typedef enum GhosttyInputAction GhosttyInputAction;

// A mouse button.
enum GhosttyMouseButton {
	GhosttyMouseButtonLeftButton = 'GMlf' /* Left mouse button. */,
	GhosttyMouseButtonRightButton = 'GMrt' /* Right mouse button. */,
	GhosttyMouseButtonMiddleButton = 'GMmd' /* Middle mouse button. */
};
typedef enum GhosttyMouseButton GhosttyMouseButton;

// Momentum phase for inertial scrolling.
enum GhosttyScrollMomentum {
	GhosttyScrollMomentumNone = 'SMno' /* No momentum. */,
	GhosttyScrollMomentumBegan = 'SMbg' /* Momentum began. */,
	GhosttyScrollMomentumChanged = 'SMch' /* Momentum changed. */,
	GhosttyScrollMomentumEnded = 'SMen' /* Momentum ended. */,
	GhosttyScrollMomentumCancelled = 'SMcn' /* Momentum cancelled. */,
	GhosttyScrollMomentumMayBegin = 'SMmb' /* Momentum may begin. */,
	GhosttyScrollMomentumStationary = 'SMst' /* Stationary. */
};
typedef enum GhosttyScrollMomentum GhosttyScrollMomentum;

@protocol GhosttyGenericMethods

- (GhosttyTerminal *) splitDirection:(GhosttySplitDirection)direction withConfiguration:(NSDictionary *)withConfiguration;  // Split a terminal in the given direction.
- (void) focus;  // Focus a terminal, bringing its window to the front.
- (void) close;  // Close a terminal.
- (void) activateWindow;  // Activate a Ghostty window, bringing it to the front.
- (void) selectTab;  // Select a tab in its window.
- (void) closeTab;  // Close a tab.
- (void) closeWindow;  // Close a window.

@end



/*
 * Ghostty Suite
 */

// The Ghostty application.
@interface GhosttyApplication : SBApplication

- (SBElementArray<GhosttyWindow *> *) windows;
- (SBElementArray<GhosttyTerminal *> *) terminals;

@property (copy, readonly) NSString *name;  // The name of the application.
@property (readonly) BOOL frontmost;  // Is this the active application?
@property (copy, readonly) GhosttyWindow *frontWindow;  // The frontmost Ghostty window.
@property (copy, readonly) NSString *version;  // The version number of the application.

- (BOOL) performAction:(NSString *)x on:(GhosttyTerminal *)on;  // Perform a Ghostty action string on a terminal.
- (NSDictionary *) newSurfaceConfigurationFrom:(NSDictionary *)from NS_RETURNS_NOT_RETAINED;  // Create a reusable surface configuration object.
- (GhosttyWindow *) newWindowWithConfiguration:(NSDictionary *)withConfiguration NS_RETURNS_NOT_RETAINED;  // Create a new Ghostty window.
- (GhosttyTab *) newTabIn:(GhosttyWindow *)in_ withConfiguration:(NSDictionary *)withConfiguration NS_RETURNS_NOT_RETAINED;  // Create a new Ghostty tab.
- (void) inputText:(NSString *)x to:(GhosttyTerminal *)to;  // Input text to a terminal as if it was pasted.
- (void) sendKey:(NSString *)x action:(GhosttyInputAction)action modifiers:(NSString *)modifiers to:(GhosttyTerminal *)to;  // Send a keyboard event to a terminal. Keys are translated once through the current keyboard layout. Dead keys do not compose with subsequent keys.
- (void) sendMouseButton:(GhosttyMouseButton)x action:(GhosttyInputAction)action modifiers:(NSString *)modifiers to:(GhosttyTerminal *)to;  // Send a mouse button event to a terminal.
- (void) sendMousePositionX:(double)x y:(double)y modifiers:(NSString *)modifiers to:(GhosttyTerminal *)to;  // Send a mouse position event to a terminal.
- (void) sendMouseScrollX:(double)x y:(double)y precision:(BOOL)precision momentum:(GhosttyScrollMomentum)momentum to:(GhosttyTerminal *)to;  // Send a mouse scroll event to a terminal.
- (BOOL) exists:(id)x;  // Verify that an object exists.
- (void) quit;  // Quit the application.

@end

// A Ghostty window containing one or more tabs.
@interface GhosttyWindow : SBObject <GhosttyGenericMethods>

- (SBElementArray<GhosttyTab *> *) tabs;
- (SBElementArray<GhosttyTerminal *> *) terminals;

- (NSString *) id;  // Stable ID for this window.
@property (copy, readonly) NSString *name;  // The title of the window.
@property (copy, readonly) GhosttyTab *selectedTab;  // The selected tab in this window.


@end

// A tab within a Ghostty window.
@interface GhosttyTab : SBObject <GhosttyGenericMethods>

- (SBElementArray<GhosttyTerminal *> *) terminals;

- (NSString *) id;  // Stable ID for this tab.
@property (copy, readonly) NSString *name;  // The title of the tab.
@property (copy) NSString *nameOverride;  // An override for the tab title. Set to an empty string to clear.
@property (readonly) NSInteger index;  // 1-based index of this tab in its window.
@property (readonly) BOOL selected;  // Whether this tab is selected in its window.
@property (copy, readonly) GhosttyTerminal *focusedTerminal;  // The currently focused terminal surface in this tab.


@end

// An individual terminal surface.
@interface GhosttyTerminal : SBObject <GhosttyGenericMethods>

- (NSString *) id;  // Stable ID for this terminal surface.
@property (copy, readonly) NSString *name;  // Current terminal title.
@property (copy) NSString *nameOverride;  // An override for the terminal title. Set to an empty string to clear.
@property (copy, readonly) NSString *workingDirectory;  // Current working directory for the terminal process.
@property (readonly) NSInteger pid;  // PID of the foreground process in this terminal.
@property (copy, readonly) NSString *tty;  // TTY device path for this terminal (e.g. /dev/ttys016).


@end
// clang-format on
