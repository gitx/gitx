#import "OpenRecentControllerCompatibility.h"

@interface PBOpenRecentControllerCompatibility (SubclassMethods)
- (void)reportFailureToOpen:(nullable NSError *)error;
@end

@implementation PBOpenRecentControllerCompatibility

@synthesize currentResults;
@synthesize possibleResults;

- (instancetype)init
{
	self = [super initWithWindowNibName:@"OpenRecentPopup"];
	if (!self)
		return nil;

	currentResults = [NSMutableArray array];
	possibleResults = [NSMutableArray array];
	for (NSURL *url in [[NSDocumentController sharedDocumentController] recentDocumentURLs]) {
		if ([url checkResourceIsReachableAndReturnError:NULL])
			[possibleResults addObject:url];
	}
	return self;
}

- (BOOL)pb_hasSelectedResult
{
	return selectedResult != nil;
}

- (void)pb_clearSelectedResult
{
	selectedResult = nil;
}

- (NSTableView *)pb_resultViewer
{
	return resultViewer;
}

- (void)pb_filterResults
{
	NSString *searchString = [searchField stringValue];
	while ([currentResults count] > 0) [currentResults removeLastObject];

	for (NSURL *url in possibleResults) {
		NSString *label = [url lastPathComponent];
		if ([searchString length] > 0) {
			NSRange range = [label rangeOfString:searchString options:NSCaseInsensitiveSearch];
			if (range.location == NSNotFound) continue;
		}
		[currentResults addObject:url];
	}

	selectedResult = [currentResults count] > 0 ? [currentResults objectAtIndex:0] : nil;
}

- (NSUInteger)pb_indexOfSelectedResult
{
	return [currentResults indexOfObject:selectedResult];
}

- (NSUInteger)pb_currentResultsCount
{
	return [currentResults count];
}

- (void)pb_selectResultAtIndex:(NSUInteger)index
{
	selectedResult = [currentResults objectAtIndex:index];
}

- (void)pb_selectAndRevealResultAtIndex:(NSUInteger)index
{
	selectedResult = [currentResults objectAtIndex:index];
	[resultViewer selectRowIndexes:[NSIndexSet indexSetWithIndex:index] byExtendingSelection:NO];
	[resultViewer scrollRowToVisible:index];
}

- (void)openSelectedResult
{
	if (selectedResult == nil)
		return;

	[[NSDocumentController sharedDocumentController] openDocumentWithContentsOfURL:selectedResult
																		   display:YES
																 completionHandler:^(NSDocument *document, BOOL alreadyOpen, NSError *error) {
																	 if (document == nil)
																		 [self reportFailureToOpen:error];
																 }];
}

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)column row:(NSInteger)row
{
	NSParameterAssert(row >= 0 && row < [currentResults count]);
	NSURL *url = [currentResults objectAtIndex:row];
	if ([[column identifier] isEqualToString:@"icon"]) {
		id icon;
		NSError *error;
		[url getResourceValue:&icon forKey:NSURLEffectiveIconKey error:&error];
		return icon;
	} else if ([[column identifier] isEqualToString:@"label"]) {
		return [url lastPathComponent];
	}
	return nil;
}

@end
