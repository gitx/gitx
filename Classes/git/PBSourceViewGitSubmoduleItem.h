//  PBSourceViewGitSubmoduleItem.h
//  GitX

#import <Foundation/Foundation.h>
#import "PBSourceViewItem.h"


@interface PBSourceViewGitSubmoduleItem : PBSourceViewItem

+ (instancetype)itemWithSubmodule:(GTSubmodule *)submodule;

@property (nonatomic, readonly) GTSubmodule *submodule;
@property (nonatomic, readonly) NSURL *path;

@end
