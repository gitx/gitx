//  PBGitStash.m
//  GitX

#import "PBGitStashCompatibility.h"
#import "PBGitCommit.h"
#import "PBGitRepository.h"

GTCommit *PBGitStashLookupCommit(PBGitRepository *repo, GTOID *stashOID)
{
	NSError *error = nil;
	return (GTCommit *)[repo.gtRepo lookUpObjectByOID:stashOID objectType:GTObjectTypeCommit error:&error];
}

NSArray<GTCommit *> *PBGitStashParents(GTCommit *commit)
{
	return [commit parents];
}

GTCommit *PBGitStashParentCommit(NSArray<GTCommit *> *parents, NSUInteger index)
{
	return [parents objectAtIndex:index];
}

PBGitCommit *PBGitStashWrapCommit(PBGitRepository *repo, GTCommit *commit)
{
	return [[PBGitCommit alloc] initWithRepository:repo andCommit:commit];
}
