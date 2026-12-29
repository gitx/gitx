//  PBHistorySearchMode.m
//  GitX

#import "PBHistorySearchMode.h"

PBHistorySearchMode PBSearchModeForInteger(NSInteger modeInteger)
{
	if (modeInteger >= PBHistorySearchModeBasic && modeInteger < PBHistorySearchModeMax) {
		return (PBHistorySearchMode)modeInteger;
	}
	return PBHistorySearchModeBasic;
}
