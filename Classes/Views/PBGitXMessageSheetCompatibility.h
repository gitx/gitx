#import "RJModalRepoSheet.h"

NS_ASSUME_NONNULL_BEGIN

@interface PBGitXMessageSheetCompatibility : RJModalRepoSheet {
	NSImageView *iconView;
	NSTextField *messageField;
	NSTextView *infoView;
	NSScrollView *scrollView;
}

@property IBOutlet NSImageView *iconView;
@property IBOutlet NSTextField *messageField;
@property IBOutlet NSTextView *infoView;
@property IBOutlet NSScrollView *scrollView;

- (void)resizeWindow;

@end

void PBGitXMessageSheetSetMessage(id sheet, id _Nullable message);
void PBGitXMessageSheetSetInfo(id sheet, id _Nullable info);

NS_ASSUME_NONNULL_END
