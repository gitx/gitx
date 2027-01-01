//  PBGitXProtocol.h
//  GitX

#import <Cocoa/Cocoa.h>
@class PBGitRepository;

NS_ASSUME_NONNULL_BEGIN

@interface PBGitXProtocol : NSURLProtocol
@end

@interface NSURLRequest (PBGitXProtocol)
@property (nonatomic, strong, nullable) PBGitRepository *repository;
@end

@interface NSMutableURLRequest (PBGitXProtocol)
@property (nonatomic, strong, nullable) PBGitRepository *repository;
@end

NS_ASSUME_NONNULL_END
