//  PBGitRevList.h
//  GitX

#import <Cocoa/Cocoa.h>

@class PBGitRepository;
@class PBGitRevSpecifier;
@class PBGitCommit;

@interface PBGitRevList : NSObject

@property (nonatomic, assign, getter=isParsing, readonly) BOOL parsing;
@property (nonatomic, strong) NSMutableArray<PBGitCommit *> *commits;

- (id)initWithRepository:(PBGitRepository *)repo rev:(PBGitRevSpecifier *)rev shouldGraph:(BOOL)graph;
- (void)loadRevisionsWithCompletionBlock:(void (^)(void))completionBlock;
- (void)cancel;

@end
