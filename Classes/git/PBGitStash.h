//  PBGitStash.h
//  GitX

#import <Foundation/Foundation.h>
#import <ObjectiveGit/ObjectiveGit.h>

@class PBGitCommit;
@class PBGitRef;
@class PBGitRepository;

NS_ASSUME_NONNULL_BEGIN

@interface PBGitStash : NSObject
@property (nonatomic, readonly) NSInteger index;
@property (nonatomic, readonly) PBGitCommit *commit;
@property (nonatomic, readonly, nullable) NSString *message;
@property (nonatomic, readonly) PBGitRef *ref;

@property (nonatomic, readonly) PBGitCommit *indexCommit;
@property (nonatomic, readonly) PBGitCommit *ancestorCommit;

- (id)initWithRepository:(nullable PBGitRepository *)repo stashOID:(nullable GTOID *)stashOID index:(NSInteger)index message:(nullable NSString *)message;

@end

NS_ASSUME_NONNULL_END
