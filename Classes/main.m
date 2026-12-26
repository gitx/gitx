//
//  main.m
//  GitTest
//
//  Created by Pieter de Bie on 13-06-08.
//  Copyright __MyCompanyName__ 2008. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "PBGitDefaults.h"

int main(int argc, const char **argv)
{
	int result;
	@autoreleasepool {
		[PBGitDefaults applyAppLanguage];
		result = NSApplicationMain(argc, argv);
	}
	return result;
}
