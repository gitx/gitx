//  ObjectiveGit+PBCategories.h
//  GitX

#import <ObjectiveGit/ObjectiveGit.h>

@interface GTCommit (PBCategories)
- (NSArray<GTOID *> *)parentOIDs;
@end
