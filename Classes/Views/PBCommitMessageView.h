//  PBCommitMessageView.h
//  GitX

#import "GitXTextView.h"

@class PBGitRepository;

@interface PBCommitMessageView : GitXTextView

@property (nonatomic, weak) PBGitRepository *repository;

@end
