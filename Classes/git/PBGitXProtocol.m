//  PBGitXProtocol.m
//  GitX

#import "PBGitXProtocol.h"
#import "PBGitXProtocolCompatibility.h"

NSString *const PBGitXProtocolRepositoryKey = @"PBGitRepository";

// Swift's URLRequest bridge copies the request, but this method returns it unchanged.
@implementation PBGitXProtocol (CanonicalRequest)

+ (NSURLRequest *)canonicalRequestForRequest:(NSURLRequest *)request
{
	return request;
}

@end

// The Objective-C client accepts nil data, which the Swift protocol does not.
void PBGitXProtocolDeliverData(NSURLProtocol *protocol, NSData *data)
{
	[protocol.client URLProtocol:protocol didLoadData:data];
}

void PBGitXProtocolDeliverResponse(NSURLProtocol *protocol)
{
	NSURLResponse *response = [[NSURLResponse alloc] initWithURL:protocol.request.URL
														MIMEType:nil
										   expectedContentLength:-1
												textEncodingName:nil];
	[protocol.client URLProtocol:protocol didReceiveResponse:response cacheStoragePolicy:NSURLCacheStorageNotAllowed];
}

@implementation NSURLRequest (PBGitXProtocol)
@dynamic repository;

- (PBGitRepository *)repository
{
	return [NSURLProtocol propertyForKey:PBGitXProtocolRepositoryKey inRequest:self];
}
@end

@implementation NSMutableURLRequest (PBGitXProtocol)
@dynamic repository;

- (void)setRepository:(PBGitRepository *)repository
{
	[NSURLProtocol setProperty:repository forKey:PBGitXProtocolRepositoryKey inRequest:self];
}

@end
