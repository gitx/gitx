//  PBGitXProtocol.h
//  GitX

#import <Cocoa/Cocoa.h>
@class PBGitRepository;

@interface PBGitXProtocol : NSURLProtocol
@end

@interface NSURLRequest (PBGitXProtocol)
@property (nonatomic, strong) PBGitRepository *repository;
@end

@interface NSMutableURLRequest (PBGitXProtocol)
@property (nonatomic, strong) PBGitRepository *repository;
@end
