//  PBSourceViewFolderItem.m
//  GitX

#import "PBSourceViewFolderItem.h"


@implementation PBSourceViewFolderItem

+ (instancetype)folderItemWithTitle:(NSString *)title
{
	return [self itemWithTitle:title];
}

- (NSString *)iconName
{
	return self.isExpanded ? @"FolderTemplate" : @"FolderClosedTemplate";
}

@end
