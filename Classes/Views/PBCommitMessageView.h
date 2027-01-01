//  PBCommitMessageView.h
//  GitX

#import "GitXTextView.h"

@class PBGitRepository;

NS_ASSUME_NONNULL_BEGIN

@interface PBCommitMessageView : GitXTextView

@property (nonatomic, weak, nullable) PBGitRepository *repository;

@end

NS_ASSUME_NONNULL_END
