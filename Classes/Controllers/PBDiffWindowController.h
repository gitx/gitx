//  PBDiffWindowController.h
//  GitX

#import <Cocoa/Cocoa.h>

@class PBGitCommit;

@interface PBDiffWindowController : NSWindowController

+ (void)showDiff:(NSString *)diff;
+ (void)showDiffWindowWithFiles:(NSArray *)filePaths fromCommit:(PBGitCommit *)startCommit diffCommit:(PBGitCommit *)diffCommit;
- (instancetype)initWithDiff:(NSString *)diff;

@property (readonly) NSString *diff;
@end
