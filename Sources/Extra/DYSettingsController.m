//
//  DYSettingsController.m —— 我们自己的简洁设置页（DY）
//  6 个功能开关 + 详细（续火花选好友/时段、本地钻石数）
//
#import "DYSettingsController.h"
#import "DAIConfig.h"
#import "DAIVideoExtractor.h"
#import "DAILiveLocalGift.h"

typedef NS_ENUM(NSInteger, DRType) { DRSwitch = 0, DRAction };

static NSDictionary *DR(DRType t, NSString *title, NSString *sub, NSString *src, NSString *key, NSString *action, NSString *icon) {
    return @{@"t": @(t), @"title": title ?: @"", @"sub": sub ?: @"", @"src": src ?: @"", @"key": key ?: @"", @"action": action ?: @"", @"icon": icon ?: @"circle"};
}
static BOOL DRValue(NSDictionary *r) {
    NSString *src = r[@"src"], *key = r[@"key"];
    @try {
        if ([src isEqualToString:@"dai"]) return [[[DAIConfig shared] valueForKey:key] boolValue];
        if ([src isEqualToString:@"sys"]) return [[NSUserDefaults standardUserDefaults] boolForKey:key];
    } @catch (__unused NSException *e) {}
    return NO;
}
static void DRSet(NSDictionary *r, BOOL on) {
    NSString *src = r[@"src"], *key = r[@"key"];
    @try {
        if ([src isEqualToString:@"dai"]) {
            [[DAIConfig shared] setValue:@(on) forKey:key];
            if (on && [key isEqualToString:@"jokerEnabled"])         [[DAIConfig shared] setValue:@YES forKey:@"hasAcceptedJokerDisclaimer"];
            if (on && [key isEqualToString:@"liveLocalGiftEnabled"]) [[DAIConfig shared] setValue:@YES forKey:@"hasAcceptedLiveGiftDisclaimer"];
            return;
        }
        if ([src isEqualToString:@"sys"]) { [[NSUserDefaults standardUserDefaults] setBool:on forKey:key]; return; }
    } @catch (__unused NSException *e) {}
}
static UIImage *DRIcon(NSString *n) {
    if (@available(iOS 13.0, *)) return [UIImage systemImageNamed:n withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:16 weight:UIImageSymbolWeightRegular]];
    return nil;
}

static NSArray *DYSections(void) {
    return @[
        @{@"title": @"功能", @"footer": @"", @"rows": @[
            DR(DRSwitch, @"伪装主页", @"他人主页封面「伪装」按钮，本机渲染", @"dai", @"jokerEnabled", @"", @"theatermasks"),
            DR(DRSwitch, @"本地礼物（虚拟）", @"仅本机、不扣真钻", @"dai", @"liveLocalGiftEnabled", @"", @"gift"),
            DR(DRSwitch, @"打开抖音自动清理缓存", @"真实清理 App 缓存", @"sys", @"dyema.cacheOnLaunch", @"", @"externaldrive"),
        ]},
        @{@"title": @"防误触（二次确认）", @"footer": @"", @"rows": @[
            DR(DRSwitch, @"关注二次确认", @"", @"dai", @"confirmFollowEnabled", @"", @"person.badge.plus"),
            DR(DRSwitch, @"点赞二次确认", @"", @"dai", @"confirmLikeEnabled", @"", @"heart"),
            DR(DRSwitch, @"收藏二次确认", @"", @"dai", @"confirmCollectEnabled", @"", @"star"),
        ]},
        @{@"title": @"更新", @"footer": @"", @"rows": @[
            DR(DRSwitch, @"屏蔽版本更新", @"抖音版本更新检测", @"sys", @"dyema.blockUpdate", @"", @"app.badge"),
            DR(DRSwitch, @"禁止热更新下发", @"阻断 ABTest 下发", @"sys", @"dyema.blockABTest", @"", @"arrow.triangle.2.circlepath"),
        ]},
        @{@"title": @"详细", @"footer": @"", @"rows": @[
            DR(DRAction, @"本地礼物：设置本地钻石数", @"自定义虚拟余额（仅本机）", @"", @"", @"giftdiamonds", @"number"),
        ]},
    ];
}

@implementation DYSettingsController

+ (void)presentFromTopViewController {
    UIViewController *top = [DAIVideoExtractor topMostViewController];
    if (!top) return;
    if ([top isKindOfClass:[DYSettingsController class]] ||
        ([top isKindOfClass:[UINavigationController class]] && [((UINavigationController *)top).viewControllers.firstObject isKindOfClass:[DYSettingsController class]])) return;
    DYSettingsController *vc = [[DYSettingsController alloc] initWithStyle:UITableViewStyleInsetGrouped];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    nav.modalPresentationStyle = UIModalPresentationFullScreen;
    [top presentViewController:nav animated:YES completion:nil];
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"DY";
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(close)];
}
- (void)close { [self dismissViewControllerAnimated:YES completion:nil]; }

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return DYSections().count; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return [DYSections()[s][@"rows"] count]; }
- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s { NSString *t = DYSections()[s][@"title"]; return t.length ? t : nil; }
- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s { NSString *f = DYSections()[s][@"footer"]; return f.length ? f : nil; }

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    NSDictionary *row = DYSections()[ip.section][@"rows"][ip.row];
    UITableViewCell *cell = [tv dequeueReusableCellWithIdentifier:@"c"];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"c"];
    cell.textLabel.text = row[@"title"];
    cell.detailTextLabel.text = row[@"sub"];
    cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
    cell.imageView.image = DRIcon(row[@"icon"]);
    cell.accessoryView = nil; cell.accessoryType = UITableViewCellAccessoryNone;
    cell.selectionStyle = UITableViewCellSelectionStyleDefault;
    if ([row[@"t"] integerValue] == DRSwitch) {
        UISwitch *sw = [[UISwitch alloc] init]; sw.tag = ip.section * 1000 + ip.row; sw.on = DRValue(row);
        [sw addTarget:self action:@selector(swChanged:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sw; cell.selectionStyle = UITableViewCellSelectionStyleNone;
    } else {
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }
    return cell;
}
- (void)swChanged:(UISwitch *)sw {
    NSInteger s = sw.tag / 1000, r = sw.tag % 1000;
    DRSet(DYSections()[s][@"rows"][r], sw.isOn);
}
- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    NSDictionary *row = DYSections()[ip.section][@"rows"][ip.row];
    if ([row[@"t"] integerValue] != DRAction) return;
    NSString *a = row[@"action"];
    if ([a isEqualToString:@"giftdiamonds"]) {
        DAIConfig *cfg = [DAIConfig shared];
        UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"本地虚拟钻石" message:@"自定义本机显示的钻石余额（仅本机，不扣真钻）" preferredStyle:UIAlertControllerStyleAlert];
        [ac addTextFieldWithConfigurationHandler:^(UITextField *tf) { tf.keyboardType = UIKeyboardTypeNumberPad; tf.text = [NSString stringWithFormat:@"%lld", cfg.liveLocalDiamondConfigured]; }];
        [ac addAction:[UIAlertAction actionWithTitle:@"保存" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *x) {
            long long v = [ac.textFields.firstObject.text longLongValue]; if (v < 0) v = 0;
            cfg.liveLocalDiamondConfigured = v; cfg.liveLocalDiamondCurrent = v;
        }]];
        [ac addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
        [self presentViewController:ac animated:YES completion:nil];
    }
}
@end
