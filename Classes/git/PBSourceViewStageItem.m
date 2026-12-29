//  PBSourceViewStageItem.m
//  GitX

#import "PBSourceViewStageItem.h"

@implementation PBSourceViewStageItem

+ (instancetype)stageItem
{
	return [[self alloc] initWithTitle:@"Stage" revSpecifier:nil];
}

- (NSString *)iconName
{
	return @"StageTemplate";
}

@end
