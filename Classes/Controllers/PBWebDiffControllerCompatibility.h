//  PBWebDiffControllerCompatibility.h
//  GitX

#import <Foundation/Foundation.h>

@class PBWebController;

NS_ASSUME_NONNULL_BEGIN

void PBWebDiffPrepare(PBWebController *controller);
BOOL PBWebDiffFinishedLoading(PBWebController *controller);
void PBWebDiffObserve(PBWebController *controller, id _Nullable diffController);
NSString *_Nullable PBWebDiffCurrentDiff(id _Nullable diffController);
void PBWebDiffCallScript(PBWebController *controller, NSString *method, NSString *argument);

NS_ASSUME_NONNULL_END
