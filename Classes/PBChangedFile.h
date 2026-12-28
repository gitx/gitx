//  PBChangedFile.h
//  GitX

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(int, PBChangedFileStatus) {
	NEW = 0,
	MODIFIED = 1,
	DELETED = 2
};

@interface PBChangedFile : NSObject
@property (copy) NSString *path;
@property (copy, nullable) NSString *commitBlobSHA;
@property (copy, nullable) NSString *commitBlobMode;
@property (assign) PBChangedFileStatus status;
@property (assign) BOOL hasStagedChanges;
@property (assign) BOOL hasUnstagedChanges;

- (nullable NSImage *)icon;
- (NSString *)indexInfo;

- (instancetype)initWithPath:(NSString *)path;
@end

NS_ASSUME_NONNULL_END
