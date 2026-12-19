#import "SurfaceApplePlugin.h"

@protocol SurfaceLiveActivitiesHandler <NSObject>
+ (void)performOperation:(NSString *)op arguments:(NSDictionary *)args completion:(SurfaceCompletion)done;
@end

SURFACE_APPLE_PLUGIN(live_activities, ^(NSString *op, NSDictionary *args, SurfaceCompletion done) {
#if TARGET_OS_IOS
    NSURL *url = [NSBundle.mainBundle.privateFrameworksURL URLByAppendingPathComponent:@"SurfaceLiveActivities.framework"];
    NSBundle *bundle = [NSBundle bundleWithURL:url];
    if (![bundle load]) { done(nil, @"missing_framework"); return; }
    Class<SurfaceLiveActivitiesHandler> handler = (Class<SurfaceLiveActivitiesHandler>)[bundle classNamed:@"SurfaceLiveActivitiesHandler"];
    if (![handler respondsToSelector:@selector(performOperation:arguments:completion:)]) {
        done(nil, @"invalid_framework"); return;
    }
    [handler performOperation:op arguments:args completion:done];
#else
    done(nil, @"unsupported_platform");
#endif
})
