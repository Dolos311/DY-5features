//
//  DYEmaEntry.m —— 只做这 6 个功能的独立小插件（不含 DYYY）
//  1 自动续火花  2 伪装主页  3 本地礼物  4 屏蔽更新  5 防误触  6 自动清缓存
//  复杂逻辑复用开源模块(DAIAutoSpark/DAIJokerProfile/DAILiveLocalGift/DAIConfirmGuard)；
//  屏蔽更新由 DYBlockUpdate.xm 提供；自动清缓存由 DYCacheCleaner 提供。
//
#import <UIKit/UIKit.h>
#import "DAIConfig.h"
#import "DAILiveLocalGift.h"
#import "DAIJokerProfile.h"
#import "DAIConfirmGuard.h"
#import "DAISettingsInjector.h"
#import "DYCacheCleaner.h"

static BOOL DYIsTarget(void) {
    NSBundle *b = [NSBundle mainBundle];
    if ([b.bundlePath.pathExtension isEqualToString:@"appex"]) return NO;
    if ([b objectForInfoDictionaryKey:@"NSExtension"]) return NO;
    NSString *bid = b.bundleIdentifier ?: @"";
    if ([bid isEqualToString:@"com.ss.iphone.ugc.Aweme"] || [bid isEqualToString:@"com.ss.iphone.ugc.aweme.lite"]) return YES;
    NSString *exe = b.executablePath.lastPathComponent;
    return [exe isEqualToString:@"Aweme"] || [exe isEqualToString:@"AwemeHM"];
}

__attribute__((constructor)) static void DYStart(void) {
    @autoreleasepool {
        if (!DYIsTarget()) return;

        NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
        if ([d objectForKey:@"dyema.cacheOnLaunch"] == nil) [d setBool:YES forKey:@"dyema.cacheOnLaunch"];
        if ([d objectForKey:@"dyema.blockUpdate"] == nil)   [d setBool:YES forKey:@"dyema.blockUpdate"];
        if ([d objectForKey:@"dyema.blockABTest"] == nil)   [d setBool:YES forKey:@"dyema.blockABTest"];
        [d synchronize];
        dispatch_async(dispatch_get_main_queue(), ^{
            [DAISettingsInjector install];   // 在抖音设置里加“DY”入口
            DAIConfig *c = [DAIConfig shared];
            c.pluginEnabled = YES;
            c.hasAcceptedNotice = YES;
            // 默认开启这 6 个功能
            if ([d objectForKey:@"dai_v103_live_gift_enabled"] == nil) c.liveLocalGiftEnabled = YES;
            c.hasAcceptedLiveGiftDisclaimer = YES;
            if ([d objectForKey:@"dai_v31_joker_enabled"] == nil) c.jokerEnabled = YES;
            c.hasAcceptedJokerDisclaimer = YES;
            if ([d objectForKey:@"dai_v104_confirm_follow"] == nil)  c.confirmFollowEnabled = YES;
            if ([d objectForKey:@"dai_v104_confirm_like"] == nil)    c.confirmLikeEnabled = YES;
            if ([d objectForKey:@"dai_v104_confirm_collect"] == nil) c.confirmCollectEnabled = YES;

            @try { [DAILiveLocalGift installIfEnabled]; } @catch (__unused NSException *e) {}
            @try { [DAIJokerProfile install]; }           @catch (__unused NSException *e) {}
            @try { [DAIConfirmGuard installIfNeeded]; }   @catch (__unused NSException *e) {}

            // 6) 打开抖音自动清理缓存（后台执行，真实清理；受开关控制）
            if ([[NSUserDefaults standardUserDefaults] boolForKey:@"dyema.cacheOnLaunch"]) {
                dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{ DYCleanCacheOnLaunch(); });
            }
        });
    }
}
