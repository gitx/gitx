#import "PBHistorySearchControllerCompatibility.h"

NS_ASSUME_NONNULL_BEGIN

@interface PBHistorySearchController : PBHistorySearchControllerCompatibility

- (BOOL)isRowInSearchResults:(NSInteger)rowIndex;
- (BOOL)hasSearchResults;
- (void)selectSearchMode:(nullable id)sender;
- (void)selectNextResult;
- (void)selectPreviousResult;
- (IBAction)stepperPressed:(nullable id)sender;
- (IBAction)updateSearch:(nullable id)sender;
- (void)setHistorySearch:(nullable NSString *)searchString mode:(PBHistorySearchMode)mode;

@end

NS_ASSUME_NONNULL_END
