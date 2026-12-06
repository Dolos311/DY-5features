//
//  DAILongPressInjector.m  (DY 精简空实现 —— 不注入任何 DAI 长按卡片)
//
#import "DAILongPressInjector.h"

@implementation DAILongPressInjector
+ (void)install { /* no-op：不安装 DAI 长按卡片 */ }
+ (void)attachToPanelIfNeeded:(UIViewController *)vc { /* no-op */ }
@end
