#import "PBGitRepositoryBinaryCompatibility.h"

#import "PBGitBinary.h"
#import "PBGitRepository_PBGitBinarySupport.h"
#import "PBMacros.h"
#import "PBTask.h"

id PBRepositoryCreateTask(PBGitRepository *repository, id arguments)
{
	NSArray *realArgs = @[ [@"--git-dir=" stringByAppendingString:repository.gitURL.path] ];
	realArgs = [realArgs arrayByAddingObjectsFromArray:arguments];
	return [PBTask taskWithLaunchPath:[PBGitBinary path] arguments:realArgs inDirectory:repository.workingDirectory];
}

id PBRepositoryTaskForArguments(PBGitRepository *repository, id arguments)
{
	return [repository taskWithArguments:arguments];
}

void PBRepositorySetTaskInput(id task, id input, BOOL onlyIfPresent)
{
	if (!onlyIfPresent || input)
		[(PBTask *)task setStandardInputData:[input dataUsingEncoding:NSUTF8StringEncoding]];
}

void PBRepositorySetTaskEnvironment(id task, id environment)
{
	if (environment)
		[(PBTask *)task setAdditionalEnvironment:environment];
}

BOOL PBRepositoryLaunchTask(id task, NSError **error)
{
	return [task launchTask:error];
}

id PBRepositoryTaskOutput(id task, BOOL trimNewline)
{
	NSString *output = [task standardOutputString];
	if (trimNewline && output.length > 1 && [output characterAtIndex:output.length - 1] == '\n')
		output = [output stringByReplacingCharactersInRange:NSMakeRange(output.length - 1, 1) withString:@""];
	return output;
}

id PBRepositorySplitCommand(id command)
{
	return [command componentsSeparatedByString:@" "];
}

void PBRepositoryLogTaskError(NSError *error)
{
	PBLogErrorImpl("-[PBGitRepository(PBGitBinarySupportDeprecated) outputForArguments:inputString:byExtendingEnvironment:retValue:]", error);
}

int PBRepositoryTaskErrorStatus(NSError *error)
{
	NSNumber *status = error.userInfo[PBTaskTerminationStatusKey];
	return status ? [status intValue] : 1;
}
