//  GTOID+JavaScript.m
//  GitX

#import "GTOID+JavaScript.h"

@implementation GTOID (JavaScript)

+ (BOOL)isSelectorExcludedFromWebScript:(SEL)aSelector
{
	return NO;
}

+ (BOOL)isKeyExcludedFromWebScript:(const char *)name
{
	return NO;
}

@end
