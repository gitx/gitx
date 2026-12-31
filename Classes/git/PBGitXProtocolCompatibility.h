#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NSString *const PBGitXProtocolRepositoryKey;
FOUNDATION_EXPORT void PBGitXProtocolDeliverData(NSURLProtocol *protocol, NSData *_Nullable data);
FOUNDATION_EXPORT void PBGitXProtocolDeliverResponse(NSURLProtocol *protocol);

NS_ASSUME_NONNULL_END
