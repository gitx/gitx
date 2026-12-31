//  PBGitXMessageSheet.m
//  GitX

#import "PBGitXMessageSheet.h"
#import "PBTask.h"


#define MaxScrollViewHeight 125.0f


@interface PBGitXMessageSheetCompatibility ()

- (void)setInfoString:(NSString *)info;

@end

void PBGitXMessageSheetSetMessage(id sheet, id message)
{
	[[sheet messageField] setStringValue:message];
}

void PBGitXMessageSheetSetInfo(id sheet, id info)
{
	[sheet setInfoString:info];
}

@implementation PBGitXMessageSheet (Factory)
#pragma mark -
#pragma mark PBGitXMessageSheet


+ (void)beginSheetWithMessage:(NSString *)message
						 info:(NSString *)info
			 windowController:(PBGitWindowController *)windowController
{
	[self beginSheetWithMessage:message
						   info:info
			   windowController:windowController
			  completionHandler:nil];
}

+ (void)beginSheetWithError:(NSError *)error
		   windowController:(PBGitWindowController *)windowController
{
	[self beginSheetWithError:error windowController:windowController completionHandler:nil];
}

+ (void)beginSheetWithMessage:(NSString *)message
						 info:(NSString *)info
			 windowController:(PBGitWindowController *)windowController
			completionHandler:(RJSheetCompletionHandler)handler
{
	PBGitXMessageSheet *sheet = [[self alloc] initWithWindowNibName:@"PBGitXMessageSheet" windowController:windowController];
	[sheet beginMessageSheetWithMessageText:message
								   infoText:info
						  completionHandler:handler];
}

+ (void)beginSheetWithError:(NSError *)error
		   windowController:(PBGitWindowController *)windowController
		  completionHandler:(RJSheetCompletionHandler)handler
{
	PBGitXMessageSheet *sheet = [[self alloc] initWithWindowNibName:@"PBGitXMessageSheet" windowController:windowController];

	NSMutableArray *messageParts = [NSMutableArray array];

	if (error.localizedFailureReason)
		[messageParts addObject:error.localizedFailureReason];

	if (error.localizedRecoverySuggestion) {
		NSString *message = NSLocalizedString(@"Maybe you could try the following:", @"PBGitXMessageSheet - localized recovery suggestion header");
		[message stringByAppendingString:@"\n"];
		[message stringByAppendingString:error.localizedRecoverySuggestion];
		[messageParts addObject:message];
	}

	NSError *taskError = error.userInfo[NSUnderlyingErrorKey];
	if (taskError && taskError.domain == PBTaskErrorDomain) {
		NSMutableArray *taskFailureLines = [NSMutableArray array];
		[taskFailureLines addObject:NSLocalizedString(@"The underlying task failed:", @"PBGitXMessageSheet - task failed header")];
		[taskFailureLines addObject:taskError.localizedDescription];
		[taskFailureLines addObject:taskError.localizedFailureReason];
		if (taskError.code == PBTaskNonZeroExitCodeError) {
			NSString *message = NSLocalizedString(@"Return code: %@", @"PBGitXMessageSheet - task return code header");
			message = [NSString stringWithFormat:message, taskError.userInfo[PBTaskTerminationStatusKey]];
			[taskFailureLines addObject:message];
		}
		[messageParts addObject:[taskFailureLines componentsJoinedByString:@"\n"]];

		if (taskError.code == PBTaskNonZeroExitCodeError) {
			NSString *message = NSLocalizedString(@"Output:", @"PBGitXMessageSheet - task output header");
			message = [message stringByAppendingString:@"\n"];
			message = [message stringByAppendingString:taskError.userInfo[PBTaskTerminationOutputKey]];
			[messageParts addObject:message];
		}
	}

	NSString *infoText = [messageParts componentsJoinedByString:@"\n\n"];

	[sheet beginMessageSheetWithMessageText:[error localizedDescription]
								   infoText:infoText
						  completionHandler:handler];
}

@end

@implementation PBGitXMessageSheetCompatibility

@synthesize iconView;
@synthesize messageField;
@synthesize infoView;
@synthesize scrollView;


- (void)setInfoString:(NSString *)info
{
	NSDictionary *attributes = @{
		NSFontAttributeName : [NSFont labelFontOfSize:[NSFont smallSystemFontSize]],
		NSForegroundColorAttributeName : [NSColor textColor],
	};
	NSAttributedString *attributedInfoString = [[NSAttributedString alloc] initWithString:info attributes:attributes];
	[[self.infoView textStorage] setAttributedString:attributedInfoString];
}


- (void)resizeWindow
{
	// resize for message text
	NSRect messageFrame = [self.messageField frame];
	NSSize boundingSize = messageFrame.size;
	boundingSize.height = 0.0f;
	NSAttributedString *attributedTitle = [self.messageField attributedStringValue];
	NSRect boundingRect = [attributedTitle boundingRectWithSize:boundingSize options:NSStringDrawingUsesLineFragmentOrigin];
	CGFloat heightDelta = boundingRect.size.height - messageFrame.size.height;
	if (heightDelta > 0.0f) {
		messageFrame.size.height += heightDelta;
		messageFrame.origin.y -= heightDelta;
		[self.messageField setFrame:messageFrame];

		NSRect scrollFrame = [self.scrollView frame];
		scrollFrame.size.height -= heightDelta;
		[self.scrollView setFrame:scrollFrame];

		NSRect windowFrame = [[self window] frame];
		windowFrame.size.height += heightDelta;
		[[self window] setFrame:windowFrame display:NO];
	}

	// resize for info text
	NSRect scrollFrame = [self.scrollView frame];
	boundingSize = [self.scrollView bounds].size;
	boundingSize.height = 0.0f;
	NSAttributedString *attributedInfo = [[self.infoView layoutManager] attributedString];
	boundingRect = [attributedInfo boundingRectWithSize:boundingSize options:NSStringDrawingUsesLineFragmentOrigin];
	heightDelta = boundingRect.size.height - scrollFrame.size.height;
	if (heightDelta > MaxScrollViewHeight)
		heightDelta = MaxScrollViewHeight;
	if (heightDelta > 0.0f) {
		NSRect windowFrame = [[self window] frame];
		windowFrame.size.height += heightDelta;
		[[self window] setFrame:windowFrame display:NO];
	}
	[self.infoView scrollRangeToVisible:NSMakeRange(0, 0)];
}


@end
