//  PBGitLane.m
//  GitX

#import "PBGitLane.h"

int PBGitLane::index() const
{
	return d_index;
}

void PBGitLane::setSha(const git_oid *sha)
{
	d_sha = *sha;
}
