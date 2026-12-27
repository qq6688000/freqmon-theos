// FGCQ 悬浮球 v5 — 日志 getenv(HOME) 纯C写 Documents+/tmp; UI 延迟 3s 等 scene 就绪后建独立 UIWindow
#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <sys/time.h>
#import <string.h>

static void CLOG(const char *fmt, ...) {
    va_list ap; va_start(ap, fmt);
    char buf[2048]; vsnprintf(buf, sizeof(buf), fmt, ap); va_end(ap);
    char *home = getenv("HOME");
    struct timeval tv; gettimeofday(&tv, NULL);
    const char *tm = "[--:--:--]";
    if (home) {
        char p[1024]; snprintf(p, sizeof(p), "%s/Documents/fgcq_float.log", home);
        FILE *f = fopen(p, "a");
        if (f) { fprintf(f, "[%02ld:%02ld:%02ld] %s\n", tv.tv_sec%3600/60, tv.tv_sec%60, tv.tv_sec%60, buf); fclose(f); }
    }
    FILE *t = fopen("/tmp/fgcq_float.log", "a");
    if (t) { fprintf(t, "[%02ld:%02ld:%02ld] %s\n", tv.tv_sec%3600/60, tv.tv_sec%60, tv.tv_sec%60, buf); fclose(t); }
    (void)tm;
}

static const char *CFG_PATH(void) {
    static char p[1024]; static int done = 0;
    if (!done) {
        char *h = getenv("HOME");
        if (h) snprintf(p, sizeof(p), "%s/Documents/fgcq_cheat.cfg", h);
        else snprintf(p, sizeof(p), "/tmp/fgcq_cheat.cfg");
        done = 1;
    }
    return p;
}

static void ReadCFG(int *sp, int *cd, int *dm) {
    *sp = 2; *cd = 0; *dm = 1;
    FILE *f = fopen(CFG_PATH(), "r");
    if (!f) return;
    char line[256];
    while (fgets(line, sizeof(line), f)) {
        if (!strncmp(line, "attackMult=", 11)) *sp = atoi(line+11);
        else if (!strncmp(line, "noCD=", 5)) *cd = atoi(line+5);
        else if (!strncmp(line, "dmgMult=", 8)) *dm = atoi(line+8);
    }
    fclose(f);
}

static void WriteCFG(int sp, int cd, int dm) {
    FILE *f = fopen(CFG_PATH(), "w");
    if (!f) { CLOG("CFG write FAIL %s", CFG_PATH()); return; }
    fprintf(f, "# FGCQ cheat cfg\nattackMult=%d\nnoCD=%d\ndmgMult=%d\n", sp, cd, dm);
    fclose(f);
    CLOG("CFG speed=%d nocd=%d dmg=%d", sp, cd, dm);
}

static void ShowPanel(UIWindow *pw) {
    @autoreleasepool {
        CGRect pf = CGRectMake(0, 0, 260, 300);
        pw.bounds = pf;
        pw.frame = CGRectMake(0, 80, 260, 300);
        pw.hidden = NO;
        pw.backgroundColor = [UIColor colorWithRed:0.05 green:0.05 blue:0.08 alpha:0.92];
        [pw.layer setCornerRadius:14];
        UIButton *hd = [UIButton buttonWithType:UIButtonTypeSystem];
        hd.frame = CGRectMake(10, 8, 200, 20);
        hd.titleLabel.font = [UIFont boldSystemFontOfSize:15];
        [hd setTitle:@"FGCQ 悬浮开关" forState:UIControlStateNormal];
        [pw addSubview:hd];
        UILabel *l1 = [[UILabel alloc] initWithFrame:CGRectMake(10, 40, 200, 16)];
        l1.text = @"攻速倍率"; l1.textColor = [UIColor lightGrayColor];
        l1.font = [UIFont systemFontOfSize:12]; [pw addSubview:l1];
        int spd[5] = {1,2,5,10,20};
        for (int i = 0; i < 5; i++) {
            UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
            b.frame = CGRectMake(10+i*48, 60, 42, 26);
            b.tag = 100+spd[i];
            b.titleLabel.font = [UIFont systemFontOfSize:13];
            [b setTitle:[NSString stringWithFormat:@"%dx", spd[i]] forState:UIControlStateNormal];
            [b addTarget:(id)pw action:@selector(spdTap:) forControlEvents:UIControlEventTouchUpInside];
            [pw addSubview:b];
        }
        UIButton *cd = [UIButton buttonWithType:UIButtonTypeSystem];
        cd.frame = CGRectMake(10, 96, 120, 26); cd.tag = 200;
        cd.titleLabel.font = [UIFont systemFontOfSize:12];
        [cd setTitle:@"无CD: 关" forState:UIControlStateNormal];
        [cd addTarget:(id)pw action:@selector(cdnTap:) forControlEvents:UIControlEventTouchUpInside];
        [pw addSubview:cd];
        UIButton *dm = [UIButton buttonWithType:UIButtonTypeSystem];
        dm.frame = CGRectMake(140, 96, 110, 26); dm.tag = 300;
        dm.titleLabel.font = [UIFont systemFontOfSize:12];
        [dm setTitle:@"伤害: 1x" forState:UIControlStateNormal];
        [dm addTarget:(id)pw action:@selector(dmgTap:) forControlEvents:UIControlEventTouchUpInside];
        [pw addSubview:dm];
        UIButton *cl = [UIButton buttonWithType:UIButtonTypeSystem];
        cl.frame = CGRectMake(10, 136, 240, 26); cl.tag = 400;
        cl.titleLabel.font = [UIFont systemFontOfSize:12];
        [cl setTitle:@"关闭面板" forState:UIControlStateNormal];
        [cl addTarget:(id)pw action:@selector(closeTap:) forControlEvents:UIControlEventTouchUpInside];
        [pw addSubview:cl];
        CLOG("panel shown");
    }
}

@interface UIWindow (FG)
- (void)spdTap:(UIButton *)b;
- (void)cdnTap:(UIButton *)b;
- (void)dmgTap:(UIButton *)b;
- (void)closeTap:(UIButton *)b;
- (void)floatTap:(id)sender;
@end
@implementation UIWindow (FG)
- (void)spdTap:(UIButton *)b {
    int sp, cd, dm; ReadCFG(&sp, &cd, &dm); sp = b.tag - 100; WriteCFG(sp, cd, dm);
}
- (void)cdnTap:(UIButton *)b {
    int sp, cd, dm; ReadCFG(&sp, &cd, &dm); cd = cd?0:1; WriteCFG(sp, cd, dm);
    [b setTitle:(cd ? @"无CD: 开" : @"无CD: 关") forState:UIControlStateNormal];
}
- (void)dmgTap:(UIButton *)b {
    int sp, cd, dm; ReadCFG(&sp, &cd, &dm); dm = (dm==1?2:(dm==2?5:(dm==5?10:1))); WriteCFG(sp, cd, dm);
    [b setTitle:[NSString stringWithFormat:@"伤害: %dx", dm] forState:UIControlStateNormal];
}
- (void)closeTap:(UIButton *)b {
    b.hidden = YES;
    for (UIView *v in [b superview].subviews) { v.hidden = YES; }
    CLOG("panel closed");
}
- (void)floatTap:(id)sender {
    UIWindow *fw = (UIWindow *)sender;
    @autoreleasepool {
        if (fw.tag == 9991) fw.tag = 9990;
        UIWindow *pw = nil;
        for (UIWindow *w in [UIApplication sharedApplication].windows) {
            if (w.tag == 9992) { pw = w; break; }
        }
        if (!pw) {
            pw = [[UIWindow alloc] initWithFrame:CGRectZero];
            pw.tag = 9992;
            pw.windowLevel = UIWindowLevelStatusBar + 1001;
            pw.rootViewController = [[UIViewController alloc] init];
            pw.hidden = YES;
        }
        pw.hidden = NO;
        [pw setRootViewController:[[UIViewController alloc] init]];
        ShowPanel(pw);
        fw.backgroundColor = [UIColor colorWithRed:0.1 green:0.2 blue:0.6 alpha:0.95];
    }
}
@end

static void BuildFloat(void) {
    @autoreleasepool {
        CLOG("buildFloat enter");
        UIWindowScene *sc = nil;
        for (UIScene *s in [UIApplication sharedApplication].connectedScenes) {
            if ([s isKindOfClass:[UIWindowScene class]]) { sc = (UIWindowScene *)s; break; }
        }
        if (!sc) { CLOG("NO UIWindowScene, connectedScenes=%lu", (unsigned long)[UIApplication sharedApplication].connectedScenes.count); return; }
        CLOG("UIWindowScene found");
        CGRect scf = [[UIScreen mainScreen] bounds];
        UIWindow *fw = [[UIWindow alloc] initWithFrame:CGRectMake(scf.size.width-52, scf.size.height-300, 44, 44)];
        fw.windowScene = sc;
        fw.windowLevel = UIWindowLevelStatusBar + 1000;
        fw.tag = 9990;
        fw.backgroundColor = [UIColor colorWithRed:0.1 green:0.2 blue:0.6 alpha:0.95];
        [fw.layer setCornerRadius:22];
        fw.rootViewController = [[UIViewController alloc] init];
        UILabel *t = [[UILabel alloc] initWithFrame:CGRectMake(12, 11, 20, 20)];
        t.text = @"挂"; t.textColor = [UIColor whiteColor];
        t.font = [UIFont boldSystemFontOfSize:17];
        [fw addSubview:t];
        UITapGestureRecognizer *g = [[UITapGestureRecognizer alloc] initWithTarget:fw action:@selector(floatTap:)];
        [fw addGestureRecognizer:g];
        [fw makeKeyAndVisible];
        fw.hidden = NO;
        CLOG("float ball window created at (%.0f,%.0f) size=%.0fx%.0f", fw.frame.origin.x, fw.frame.origin.y, fw.frame.size.width, fw.frame.size.height);
    }
}

// 定义空类，用 +load 作为主入口（ObjC 运行时自动调用，不依赖 __mod_init_func/constructor 段）
@interface FGCQFloater : NSObject @end
@implementation FGCQFloater
+ (void)load {
    @autoreleasepool {
        CLOG("=== fgcq_float +load fired ===");
        CLOG("HOME=%s", getenv("HOME") ? getenv("HOME") : "(null)");
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3*NSEC_PER_SEC), dispatch_get_main_queue(), ^(void){
        @autoreleasepool {
            CLOG("dispatch_after 3s -> BuildFloat");
            BuildFloat();
        }
    });
}
@end

// 保留 constructor 兜底（若 +load 不触发）
__attribute__((constructor))
static void _cheat_init(void) {
    @autoreleasepool {
        CLOG("=== fgcq_float dylib constructor fired ===");
    }
}