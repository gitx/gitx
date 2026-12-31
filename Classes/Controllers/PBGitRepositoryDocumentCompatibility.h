//  PBGitRepositoryDocumentCompatibility.h
//  GitX

#import <Cocoa/Cocoa.h>

@class PBGitRepository;
@class PBGitRevSpecifier;
@class PBGitWindowController;

extern NSString * _Null_unspecified PBGitRepositoryDocumentType;

NS_ASSUME_NONNULL_BEGIN

@interface PBGitRepositoryDocumentCompatibility : NSDocument

@property (nonatomic, strong, readonly, nullable) PBGitRepository *repository;


// Scripting Bridge
+ (NSArray<NSString *> *)openOptionsFromAppleEvent:(nullable NSAppleEventDescriptor *)event;
- (void)handleGitXScriptingArguments:(nullable NSArray *)arguments;
- (void)findInModeScriptCommand:(nullable NSScriptCommand *)command;

- (void)selectRevisionSpecifier:(PBGitRevSpecifier *)specifier;

- (nullable PBGitWindowController *)windowController;

@end

NS_ASSUME_NONNULL_END
