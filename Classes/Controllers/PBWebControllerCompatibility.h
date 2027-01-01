//  PBWebControllerCompatibility.h
//  GitX

#import <Cocoa/Cocoa.h>
#import <WebKit/WebKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PBWebControllerCompatibility : NSObject {
	NSString *startFile;
	BOOL finishedLoading;

	// For async git reading
	NSMapTable *callbacks;

	// For the repository access
	__weak IBOutlet id repository;
}

@property (weak, nullable) IBOutlet WebView *view;
@property (nullable) NSString *startFile;
@property (weak, nullable) id repository;

- (nullable WebScriptObject *)script;
- (void)closeView;
- (NSRect)frameForWebView;
- (void)preferencesChanged;
- (void)effectiveAppearanceDidChange:(nullable NSNotification *)notification;
- (void)pb_markFinishedLoading;
@end

void PBWebControllerExposeToScript(PBWebControllerCompatibility *controller);
BOOL PBWebControllerIsExternalRequest(id _Nullable request);
void PBWebControllerOpenExternalRequest(id _Nullable listener, id _Nullable request);
void PBWebControllerUseNavigation(id _Nullable listener);

NS_ASSUME_NONNULL_END
