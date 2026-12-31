#import <XCTest/XCTest.h>

#import "PBGitXProtocol.h"
#import "PBGitRepository_PBGitBinarySupport.h"

@interface PBGitXProtocolTestTask : PBTask
@property (nonatomic, copy) void (^completion)(NSData *, NSError *);
@property (nonatomic) NSUInteger terminationCount;
@end

@implementation PBGitXProtocolTestTask

- (void)performTaskWithCompletionHandler:(void (^)(NSData *, NSError *))completionHandler
{
	self.completion = completionHandler;
}

- (void)terminate
{
	self.terminationCount++;
}

@end

@interface PBGitXProtocolTestRepository : PBGitRepository
@property (nonatomic, strong) PBGitXProtocolTestTask *stubTask;
@property (nonatomic, copy) NSArray *arguments;
@end

@implementation PBGitXProtocolTestRepository

- (PBTask *)taskWithArguments:(NSArray *)arguments
{
	self.arguments = arguments;
	return self.stubTask;
}

@end

@interface PBGitXProtocolTestClient : NSObject <NSURLProtocolClient>
@property (nonatomic, strong) NSMutableArray<NSString *> *events;
@property (nonatomic, strong) NSURLResponse *response;
@property (nonatomic) NSURLCacheStoragePolicy cachePolicy;
@property (nonatomic, strong) NSData *data;
@property (nonatomic, strong) NSError *error;
@end

@implementation PBGitXProtocolTestClient

- (instancetype)init
{
	self = [super init];
	if (self) {
		_events = [NSMutableArray array];
	}
	return self;
}

- (void)URLProtocol:(NSURLProtocol *)protocol didReceiveResponse:(NSURLResponse *)response cacheStoragePolicy:(NSURLCacheStoragePolicy)policy
{
	[self.events addObject:@"response"];
	self.response = response;
	self.cachePolicy = policy;
}

- (void)URLProtocol:(NSURLProtocol *)protocol didLoadData:(NSData *)data
{
	[self.events addObject:@"data"];
	self.data = data;
}

- (void)URLProtocol:(NSURLProtocol *)protocol didFailWithError:(NSError *)error
{
	[self.events addObject:@"error"];
	self.error = error;
}

- (void)URLProtocolDidFinishLoading:(NSURLProtocol *)protocol
{
	[self.events addObject:@"finish"];
}

- (void)URLProtocol:(NSURLProtocol *)protocol wasRedirectedToRequest:(NSURLRequest *)request redirectResponse:(NSURLResponse *)response
{
}
- (void)URLProtocol:(NSURLProtocol *)protocol cachedResponseIsValid:(NSCachedURLResponse *)cachedResponse
{
}
- (void)URLProtocol:(NSURLProtocol *)protocol didReceiveAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge
{
}
- (void)URLProtocol:(NSURLProtocol *)protocol didCancelAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge
{
}

@end

@interface PBGitXProtocolTests : XCTestCase
@end

@implementation PBGitXProtocolTests

- (void)testSchemeAndCanonicalRequest
{
	NSURLRequest *request = [NSURLRequest requestWithURL:[NSURL URLWithString:@"GiTx://abc/file"]];
	XCTAssertTrue([PBGitXProtocol canInitWithRequest:request]);
	XCTAssertFalse([PBGitXProtocol canInitWithRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:@"https://example.com/"]]]);
	XCTAssertEqual([PBGitXProtocol canonicalRequestForRequest:request], request);
}

- (void)testRepositoryIsPreservedByRequestCopy
{
	NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:@"gitx://abc/file"]];
	PBGitXProtocolTestRepository *repository = [PBGitXProtocolTestRepository new];
	XCTAssertNil(request.repository);
	request.repository = repository;
	XCTAssertEqual(request.repository, repository);
	NSURLRequest *copiedRequest = [request copy];
	XCTAssertEqual(copiedRequest.repository, repository);
	request.repository = nil;
	XCTAssertNil(request.repository);
}

- (void)testMissingRepositoryFailsWithoutResponse
{
	NSURLRequest *request = [NSURLRequest requestWithURL:[NSURL URLWithString:@"gitx://abc/file"]];
	PBGitXProtocolTestClient *client = [PBGitXProtocolTestClient new];
	PBGitXProtocol *protocol = [[PBGitXProtocol alloc] initWithRequest:request cachedResponse:nil client:client];
	[protocol startLoading];
	XCTAssertEqualObjects(client.events, (@[ @"error" ]));
	XCTAssertEqualObjects(client.error.domain, NSURLErrorDomain);
	XCTAssertEqual(client.error.code, 0);
}

- (void)testLoadingReturnsResponseThenBlobData
{
	NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:@"gitx://abc/dir%20name/file.txt?ignored=1"]];
	PBGitXProtocolTestRepository *repository = [PBGitXProtocolTestRepository new];
	repository.stubTask = [PBGitXProtocolTestTask new];
	request.repository = repository;
	PBGitXProtocolTestClient *client = [PBGitXProtocolTestClient new];
	PBGitXProtocol *protocol = [[PBGitXProtocol alloc] initWithRequest:request cachedResponse:nil client:client];
	[protocol startLoading];

	XCTAssertEqualObjects(repository.arguments, (@[ @"cat-file", @"blob", @"abc:dir name/file.txt" ]));
	XCTAssertEqualObjects(client.events, (@[ @"response" ]));
	XCTAssertEqualObjects(client.response.URL, request.URL);
	XCTAssertEqual(client.response.expectedContentLength, -1);
	XCTAssertEqual(client.cachePolicy, NSURLCacheStorageNotAllowed);
	NSData *data = [@"blob" dataUsingEncoding:NSUTF8StringEncoding];
	XCTAssertNotNil(repository.stubTask.completion);
	repository.stubTask.completion(data, nil);
	XCTAssertEqualObjects(client.events, (@[ @"response", @"data", @"finish" ]));
	XCTAssertEqualObjects(client.data, data);
}

- (void)testTaskErrorAndCancellation
{
	NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:@"gitx://abc/"]];
	PBGitXProtocolTestRepository *repository = [PBGitXProtocolTestRepository new];
	repository.stubTask = [PBGitXProtocolTestTask new];
	request.repository = repository;
	PBGitXProtocolTestClient *client = [PBGitXProtocolTestClient new];
	PBGitXProtocol *protocol = [[PBGitXProtocol alloc] initWithRequest:request cachedResponse:nil client:client];
	[protocol stopLoading];
	[protocol startLoading];
	XCTAssertEqualObjects(repository.arguments, (@[ @"cat-file", @"blob", @"abc:" ]));
	[protocol stopLoading];
	XCTAssertEqual(repository.stubTask.terminationCount, 1u);

	NSError *error = [NSError errorWithDomain:@"test" code:42 userInfo:nil];
	repository.stubTask.completion([@"ignored" dataUsingEncoding:NSUTF8StringEncoding], error);
	XCTAssertEqualObjects(client.events, (@[ @"response", @"error" ]));
	XCTAssertEqual(client.error, error);
}

- (void)testNilDataWithoutErrorIsForwarded
{
	NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:@"gitx://abc/file"]];
	PBGitXProtocolTestRepository *repository = [PBGitXProtocolTestRepository new];
	repository.stubTask = [PBGitXProtocolTestTask new];
	request.repository = repository;
	PBGitXProtocolTestClient *client = [PBGitXProtocolTestClient new];
	PBGitXProtocol *protocol = [[PBGitXProtocol alloc] initWithRequest:request cachedResponse:nil client:client];

	[protocol startLoading];
	repository.stubTask.completion(nil, nil);
	XCTAssertEqualObjects(client.events, (@[ @"response", @"data", @"finish" ]));
	XCTAssertNil(client.data);
}

- (void)testEmptyPath
{
	NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:@"gitx://abc"]];
	PBGitXProtocolTestRepository *repository = [PBGitXProtocolTestRepository new];
	repository.stubTask = [PBGitXProtocolTestTask new];
	request.repository = repository;
	PBGitXProtocolTestClient *client = [PBGitXProtocolTestClient new];
	PBGitXProtocol *protocol = [[PBGitXProtocol alloc] initWithRequest:request cachedResponse:nil client:client];

	XCTAssertThrowsSpecificNamed([protocol startLoading], NSException, NSRangeException);
}

@end
