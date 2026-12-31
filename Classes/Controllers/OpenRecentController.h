//  OpenRecentController.h
//  GitX

#import "OpenRecentControllerCompatibility.h"

NS_ASSUME_NONNULL_BEGIN

@interface OpenRecentController : PBOpenRecentControllerCompatibility <NSTableViewDataSource, NSTableViewDelegate>

- (void)hide;
- (void)show;
- (void)openSelectedResult;
- (void)reportFailureToOpen:(nullable NSError *)error;

- (IBAction)doSearch:(nullable id)sender;
- (IBAction)changeSelection:(nullable id)sender;
- (IBAction)tableDoubleClick:(nullable id)sender;


@end

NS_ASSUME_NONNULL_END
