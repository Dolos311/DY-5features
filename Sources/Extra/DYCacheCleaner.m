//
//  DYCacheCleaner.m
//
#import "DYCacheCleaner.h"

void DYCleanCacheOnLaunch(void) {
    @autoreleasepool {
        NSFileManager *fm = [NSFileManager defaultManager];
        NSString *home = NSHomeDirectory();   // 抖音 App 沙盒
        NSArray *rels = @[@"Library/Caches", @"tmp"];
        for (NSString *rel in rels) {
            NSString *dir = [home stringByAppendingPathComponent:rel];
            NSArray *items = [fm contentsOfDirectoryAtPath:dir error:nil];
            for (NSString *it in items) {
                [fm removeItemAtPath:[dir stringByAppendingPathComponent:it] error:nil];
            }
        }
    }
}
