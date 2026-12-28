//  PBQLTextView.h
//  GitX

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@class PBGitHistoryController;

@interface PBQLTextView : NSTextView
@property (nonatomic, weak, nullable) IBOutlet PBGitHistoryController *controller;

@end

NS_ASSUME_NONNULL_END
