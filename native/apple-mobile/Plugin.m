#import "SurfaceApplePlugin.h"
#define SurfacePendingOperation SurfaceActivityUpdate
#include "../apple-operation.h"
#include <math.h>

@protocol SurfaceLiveActivitiesHandler <NSObject>
+ (void)performOperation:(NSString *)op arguments:(NSDictionary *)args completion:(SurfaceCompletion)done;
@end

static BOOL activityID(id key) {
    return surfaceMatches(key, @"\\A[a-zA-Z0-9_-]{1,128}\\z");
}

SURFACE_APPLE_PLUGIN(live_activities, ^(NSString *op, NSDictionary *args, SurfaceCompletion done) {
#if TARGET_OS_IOS
    BOOL start = [op isEqual:@"start"];
    if (!start && ![op isEqual:@"update"] && ![op isEqual:@"end"]) { done(nil, @"unknown_operation"); return; }
    NSString *key = args[@"id"];
    NSNumber *progress = args[@"progress"];
    if (!surfaceText(args[@"title"], 160) || !(start ? [key isEqual:@""] : activityID(key)) ||
        ![progress isKindOfClass:NSNumber.class] || surfaceBoolean(progress) || !isfinite(progress.doubleValue) ||
        progress.doubleValue < 0 || progress.doubleValue > 1) { done(nil, @"invalid_request"); return; }
    SurfaceActivityUpdate *request = [SurfaceActivityUpdate begin:^(id value, NSString *error) {
        if (!error && !(start ? activityID(value) : [key isEqual:value])) error = @"invalid_activity";
        done(error ? nil : value, error);
    } seconds:30 timeout:@"activity_timeout"];
    @try {
        NSURL *url = [NSBundle.mainBundle.privateFrameworksURL URLByAppendingPathComponent:@"SurfaceLiveActivities.framework"];
        NSBundle *bundle = url ? [NSBundle bundleWithURL:url] : nil;
        if (![bundle load]) { [request resolve:nil error:@"missing_framework"]; return; }
        Class<SurfaceLiveActivitiesHandler> handler =
            (Class<SurfaceLiveActivitiesHandler>)[bundle classNamed:@"SurfaceLiveActivitiesHandler"];
        if (![handler respondsToSelector:@selector(performOperation:arguments:completion:)]) {
            [request resolve:nil error:@"invalid_framework"]; return;
        }
        [handler performOperation:op arguments:args completion:request.callback];
    } @catch (NSException *exception) {
        [request resolve:nil error:@"activity_unavailable"];
    }
#else
    done(nil, @"unsupported_platform");
#endif
})
