//  PBSourceViewStageItem.m
//  GitX

#import "PBSourceViewStageItem.h"

// Objective-C allocation preserves factories called on Objective-C subclasses.
@implementation PBSourceViewStageItem (Factory)

+ (instancetype)stageItem
{
	return [[self alloc] initWithTitle:@"Stage" revSpecifier:nil];
}

@end
