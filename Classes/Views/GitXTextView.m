//  GitXTextView.m
//  GitX

#import "GitXTextView.h"

@implementation GitXTextView (Defaults)

+ (void)initialize
{
	if (self != [GitXTextView class]) return;

	[[NSUserDefaults standardUserDefaults] registerDefaults:@{
		@"GitXTextViewAutomaticDashSubstitutionEnabled" : @NO,
		@"GitXTextViewAutomaticDataDetectionEnabled" : @NO,
		@"GitXTextViewAutomaticLinkDetectionEnabled" : @YES,
		@"GitXTextViewAutomaticQuoteSubstitutionEnabled" : @NO,
		@"GitXTextViewAutomaticSpellingCorrectionEnabled" : @NO,
		@"GitXTextViewAutomaticTextReplacementEnabled" : @NO,
		@"GitXTextViewSmartInsertDeleteEnabled" : @YES,
	}];
}

@end
