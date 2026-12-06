//
//  DYSettingsController.m —— 我们自己的简洁设置页（DY）
//  用 DAI 的接口(DAIConfig/模块)，但页面完全自己写（不搬 DAI 的丑页面）。
//  已补全：伪装的详细项、本地礼物的财富等级/榜一/进场横幅等。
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
    DAIConfig *c = [DAIConfig shared];
    return @[
        @{@"title": @"功能", @"footer": @"", @"rows": @[
            DR(DRSwitch, @"伪装主页", @"到他人主页点封面右上「伪装」按钮选目标", @"dai", @"jokerEnabled", @"", @"theatermasks"),
            DR(DRSwitch, @"本地礼物（虚拟）", @"仅本机、零真钻", @"dai", @"liveLocalGiftEnabled", @"", @"gift"),
            DR(DRSwitch, @"打开抖音自动清理缓存", @"真实清理 App 缓存", @"sys", @"dyema.cacheOnLaunch", @"", @"externaldrive"),
        ]},
        @{@"title": @"伪装主页（详细）", @"footer": @"伪装仅本机渲染，不改服务器/对方账号。", @"rows": @[
            DR(DRSwitch, @"重启自动还原", @"重启抖音后恢复真实主页", @"dai", @"jokerAutoRestoreOnRestart", @"", @"arrow.counterclockwise"),
            DR(DRSwitch, @"下拉刷新还原", @"在「我」页下拉即恢复", @"dai", @"jokerPullRefreshRestore", @"", @"hand.draw"),
        ]},
        @{@"title": @"本地礼物（详细）", @"footer": @"全部仅本机显示，不扣真钻。", @"rows": @[
            DR(DRAction, @"本地钻石数", [NSString stringWithFormat:@"%lld", c.liveLocalDiamondConfigured], @"", @"", @"giftdiamonds", @"number"),
            DR(DRSwitch, @"自定义财富等级", @"礼物栏显示 Lv.1~75", @"dai", @"liveLocalWealthLevelEnabled", @"", @"crown"),
            DR(DRAction, @"财富等级 (1-75)", [NSString stringWithFormat:@"Lv.%ld", (long)c.liveLocalWealthLevel], @"", @"", @"wealthlevel", @"crown.fill"),
            DR(DRSwitch, @"榜一同步", @"在线观众榜榜一同源", @"dai", @"liveLocalSyncRankEnabled", @"", @"list.number"),
            DR(DRSwitch, @"进场横幅", @"进入直播间展示横幅", @"dai", @"liveLocalEnterBannerEnabled", @"", @"rectangle.topthird.inset.filled"),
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
        [self editNumberWithTitle:@"本地虚拟钻石" message:@"自定义本机显示的钻石余额（仅本机，不扣真钻）"
                            value:[DAIConfig shared].liveLocalDiamondConfigured min:0 max:999999999 changed:^(long long v) {
            [DAIConfig shared].liveLocalDiamondConfigured = v;
            [DAIConfig shared].liveLocalDiamondCurrent = v;
        }];
    } else if ([a isEqualToString:@"wealthlevel"]) {
        [self editNumberWithTitle:@"财富等级" message:@"1 ~ 75（本机礼物栏显示）"
                            value:[DAIConfig shared].liveLocalWealthLevel min:1 max:75 changed:^(long long v) {
            [DAIConfig shared].liveLocalWealthLevel = (NSInteger)v;
        }];
    }
}
- (void)editNumberWithTitle:(NSString *)title message:(NSString *)msg value:(long long)value min:(long long)minv max:(long long)maxv changed:(void (^)(long long))changed {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:title message:msg preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf) { tf.keyboardType = UIKeyboardTypeNumberPad; tf.text = [NSString stringWithFormat:@"%lld", value]; }];
    __weak typeof(self) weakSelf = self;
    [ac addAction:[UIAlertAction actionWithTitle:@"保存" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *x) {
        long long v = [ac.textFields.firstObject.text longLongValue];
        if (v < minv) v = minv; if (v > maxv) v = maxv;
        if (changed) changed(v);
        [weakSelf.tableView reloadData];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}
@end
