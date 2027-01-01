#import <Foundation/Foundation.h>
#import "PBTask.h"

@class PBGitRepository;

NS_ASSUME_NONNULL_BEGIN

id PBRepositoryCreateTask(PBGitRepository *repository, id _Nullable arguments);
id _Nullable PBRepositoryTaskForArguments(PBGitRepository *repository, id _Nullable arguments);
void PBRepositorySetTaskInput(id _Nullable task, id _Nullable input, BOOL onlyIfPresent);
void PBRepositorySetTaskEnvironment(id _Nullable task, id _Nullable environment);
BOOL PBRepositoryLaunchTask(id _Nullable task, NSError *_Nullable *_Nullable error);
id _Nullable PBRepositoryTaskOutput(id _Nullable task, BOOL trimNewline);
id _Nullable PBRepositorySplitCommand(id _Nullable command);
void PBRepositoryLogTaskError(NSError *_Nullable error);
int PBRepositoryTaskErrorStatus(NSError *_Nullable error);

NS_ASSUME_NONNULL_END
