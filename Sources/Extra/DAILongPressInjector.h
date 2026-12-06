//
//  DAILongPressInjector.h  (DY 精简空实现)
//  我们不需要 DAI 那张自带边框的长按卡片；这里只保留类名与
//  JokerProfile 会调用的 attachToPanelIfNeeded: 空方法，用于满足编译与调用。
//
#import <UIKit/UIKit.h>

@interface DAILongPressInjector : NSObject
+ (void)install;
+ (void)attachToPanelIfNeeded:(UIViewController *)vc;
@end
