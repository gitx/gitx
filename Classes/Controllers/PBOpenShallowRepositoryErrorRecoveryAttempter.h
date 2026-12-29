//  PBOpenShallowRepositoryErrorRecoveryAttempter.h
//  GitX

#import <Foundation/Foundation.h>

@interface PBOpenShallowRepositoryErrorRecoveryAttempter : NSObject

- (instancetype)initWithURL:(NSURL *)url;

+ (NSArray<NSString *> *)errorDialogButtonNames;

@end