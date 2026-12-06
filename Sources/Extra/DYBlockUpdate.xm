//
//  DYBlockUpdate.xm  —— 屏蔽抖音检测更新 + 禁止 ABTest 热更新下发（自写，默认开）
//  键：dyema.blockUpdate / dyema.blockABTest
//
#import <UIKit/UIKit.h>

static BOOL DYOn(NSString *k) { NSUserDefaults *d = [NSUserDefaults standardUserDefaults]; return [d objectForKey:k] == nil ? YES : [d boolForKey:k]; }
static void DYClose(id cb) { if (cb) { void (^b)(void) = cb; b(); } }

%hook AWEVersionUpdateManager
- (void)startVersionUpdateWorkflow:(id)a completion:(id)c { if (DYOn(@"dyema.blockUpdate")) { DYClose(c); return; } %orig; }
- (id)workflow { return DYOn(@"dyema.blockUpdate") ? nil : %orig; }
- (id)badgeModule { return DYOn(@"dyema.blockUpdate") ? nil : %orig; }
- (BOOL)canShow { return DYOn(@"dyema.blockUpdate") ? NO : %orig; }
- (void)_showUpgradeIfNeeded { if (DYOn(@"dyema.blockUpdate")) return; %orig; }
- (void)_showUpgradeModal { if (DYOn(@"dyema.blockUpdate")) return; %orig; }
%end

%hook AWECheckVersionTask
+ (void)execute { if (DYOn(@"dyema.blockUpdate")) return; %orig; }
%end

%hook AWENewVersionAlertUtils
+ (BOOL)appShouldRemindNewVersion { return DYOn(@"dyema.blockUpdate") ? NO : %orig; }
%end
%hook AWENewVersionAlertManager
- (BOOL)canShow { return DYOn(@"dyema.blockUpdate") ? NO : %orig; }
%end

%hook AWEVersionUpdateAlert
- (BOOL)canShow { return DYOn(@"dyema.blockUpdate") ? NO : %orig; }
- (BOOL)canShowWithUpgradeStatus { return DYOn(@"dyema.blockUpdate") ? NO : %orig; }
- (BOOL)isUpgradeStatusVersionValid { return DYOn(@"dyema.blockUpdate") ? NO : %orig; }
- (BOOL)versionCompareForNeedUpgrade { return DYOn(@"dyema.blockUpdate") ? NO : %orig; }
- (void)showWithCloseCallback:(id)cb { if (DYOn(@"dyema.blockUpdate")) { DYClose(cb); return; } %orig; }
- (void)_showUpgradeModal { if (DYOn(@"dyema.blockUpdate")) return; %orig; }
- (void)showDialog { if (DYOn(@"dyema.blockUpdate")) return; %orig; }
- (void)requestNewVersion { if (DYOn(@"dyema.blockUpdate")) return; %orig; }
%end

%hook AWEVersionUpdatePopup
- (BOOL)isShowing { return DYOn(@"dyema.blockUpdate") ? NO : %orig; }
- (void)showDialog { if (DYOn(@"dyema.blockUpdate")) return; %orig; }
- (void)showInfoPanel { if (DYOn(@"dyema.blockUpdate")) return; %orig; }
%end

%hook AWEVersionUpdateWorkflow
- (void)startVersionUpdateWorkflow:(id)r completion:(id)c { if (DYOn(@"dyema.blockUpdate")) { DYClose(c); return; } %orig; }
%end

%hook AWETeenVersionUpdateManager
- (BOOL)canShow { return DYOn(@"dyema.blockUpdate") ? NO : %orig; }
- (void)showWithCloseCallback:(id)cb { if (DYOn(@"dyema.blockUpdate")) { DYClose(cb); return; } %orig; }
%end

%hook AWEABTestManager
- (void)setAbTestData:(id)d { if (DYOn(@"dyema.blockABTest")) return; %orig; }
- (void)incrementalUpdateData:(id)d unchangedKeyList:(id)k { if (DYOn(@"dyema.blockABTest")) return; %orig; }
- (void)overrideABTestData:(id)d needCleanCache:(BOOL)c { if (DYOn(@"dyema.blockABTest")) return; %orig; }
- (void)_saveABTestData:(id)d { if (DYOn(@"dyema.blockABTest")) return; %orig; }
- (void)fetchConfiguration:(id)a { if (DYOn(@"dyema.blockABTest")) return; %orig; }
%end
