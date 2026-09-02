//
//  SceneDelegate.m
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 18/08/2025.
//

#import "SceneDelegate.h"
#import <TelematicsSDK//TelematicsSDK.h>
#import "FullScreenImageViewController.h"
#import "FeedViewController.h"
#import "BaseConfigurator.h"
#import "MainConfigurator.h"
#import "WiFiGPSChecker.h"

@interface SceneDelegate ()

@end

@implementation SceneDelegate

+ (SceneDelegate*)sceneDelegate {
    UIScene *scene = [[[[UIApplication sharedApplication] connectedScenes] allObjects] firstObject];
    return (SceneDelegate*)scene.delegate;
}

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions {
    if (![scene isKindOfClass:[UIWindowScene class]]) {
        return;
    }
    
    UIWindowScene *windowScene = (UIWindowScene *)scene;
    self.window = [[UIWindow alloc] initWithWindowScene:windowScene];
    [self.window makeKeyAndVisible];
    [self.window setOverrideUserInterfaceStyle:UIUserInterfaceStyleLight];
 
    UIImage *image = [UIImage imageNamed:@"damoov_launch"];
    FullScreenImageViewController *splashVC = [[FullScreenImageViewController alloc] initWithImage:image];
    self.window.rootViewController = splashVC;
    
    [self updateRootController];
    
    if (@available(iOS 15.0, *)) {
        UINavigationBarAppearance *navBarAppearance = [[UINavigationBarAppearance alloc] init];
        navBarAppearance.backgroundColor = [Color officialGreenColor];
        [navBarAppearance configureWithOpaqueBackground];
        [UINavigationBar appearance].standardAppearance = navBarAppearance;
        [UINavigationBar appearance].scrollEdgeAppearance = navBarAppearance;
    }
}

- (void)sceneDidDisconnect:(UIScene *)scene {
    
}

- (void)sceneDidBecomeActive:(UIScene *)scene {
    [[RPEntry instance] sceneDidBecomeActive:scene];
    [WiFiGPSChecker sharedChecker].checkAccess = YES;
    [[UIApplication sharedApplication] setApplicationIconBadgeNumber:0];
    
    [[UNUserNotificationCenter currentNotificationCenter]
     getNotificationSettingsWithCompletionHandler:^(UNNotificationSettings * _Nonnull settings) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (settings.authorizationStatus == UNAuthorizationStatusAuthorized) {
                [[UIApplication sharedApplication] registerForRemoteNotifications];
            }
        });
    }];
}

- (void)sceneWillResignActive:(UIScene *)scene {
    
}

- (void)sceneWillEnterForeground:(UIScene *)scene {
    [[APIClient shared] startReaching];
    [[RPEntry instance] sceneWillEnterForeground:scene];
}

- (void)sceneDidEnterBackground:(UIScene *)scene {
    [[APIClient shared] stopReaching];
    [[RPEntry instance] sceneDidEnterBackground:scene];
}

- (void)scene:(UIScene *)scene openURLContexts:(NSSet<UIOpenURLContext *> *)URLContexts {
    UIOpenURLContext *urlContext = URLContexts.allObjects.firstObject;
    if (!urlContext) {
        return;
    }
    NSURL *url = urlContext.URL;

    // DEEP LINKS USE CASES
    UITabBarController *tabBar = (UITabBarController *)self.window.rootViewController;

    if ([[url absoluteString] isEqualToString:@"telematicsapp://dashboard"]) {
        [tabBar setSelectedIndex:[[BaseConfigurator sharedInstance].dashboardTabBarNumber intValue]];
    } else if ([[url absoluteString] isEqualToString:@"telematicsapp://feed"]) {
        [tabBar setSelectedIndex:[[BaseConfigurator sharedInstance].feedTabBarNumber intValue]];
    } else if ([[url absoluteString] isEqualToString:@"telematicsapp://rewards"]) {
        [tabBar setSelectedIndex:[[BaseConfigurator sharedInstance].rewardsTabBarNumber intValue]];
    } else if ([[url absoluteString] isEqualToString:@"telematicsapp://profile"]) {
        [tabBar setSelectedIndex:[[BaseConfigurator sharedInstance].profileTabBarNumber intValue]];
    }
}

#pragma mark - Deeplink Activity

- (void)scene:(UIScene *)scene continueUserActivity:(NSUserActivity *)userActivity {
    if ([userActivity.activityType isEqualToString:NSUserActivityTypeBrowsingWeb]) {
        NSURL *url = userActivity.webpageURL;
        if (url) {
            NSLog(@"Universal link: %@", url.absoluteString);
        }
    }
}

- (void)updateRootController {
    //RUN ROOT STORYBOARD
    
    BOOL loggedIn = [GeneralService sharedService].isLoggedOn;
    
    if (!loggedIn) {
        [[RPEntry instance] logout];
        UIViewController* rootVc = [[UIStoryboard storyboardWithName:@"AuthV2" bundle:nil] instantiateInitialViewController];
        self.window.rootViewController = rootVc;
        [self.window makeKeyAndVisible];
        [UIView transitionWithView:self.window
                          duration:0.3
                           options:UIViewAnimationOptionTransitionCrossDissolve
                        animations:nil
                        completion:nil];
        return;
    }
    
    __weak typeof(self) weakSelf = self;
    [[GeneralService sharedService] loadProfileFromServer:^(BOOL success, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [[RPEntry instance] setDeviceIDWithDeviceId:[GeneralService sharedService].device_token_number
                                                  error:nil];
            
            UIViewController* rootVC;
            if ([GeneralService sharedService].simpleMode) {
                rootVC = [[UIStoryboard storyboardWithName:@"StrictMode" bundle:nil] instantiateInitialViewController];
            } else {
                rootVC = [[UIStoryboard storyboardWithName:@"MainTabBar" bundle:nil] instantiateInitialViewController];
            }
            weakSelf.window.rootViewController = rootVC;
            [weakSelf.window makeKeyAndVisible];
            [UIView transitionWithView:weakSelf.window
                              duration:0.3
                               options:UIViewAnimationOptionTransitionCrossDissolve
                            animations:nil
                            completion:nil];
        });
    }];
}


- (UIWindow *)currentWindow {
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]]) {
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            if (windowScene.windows.firstObject) {
                return windowScene.windows.firstObject;
            }
        }
    }
    return nil;
}

- (UIWindow *)currentForegroundWindow {
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (scene.activationState == UISceneActivationStateForegroundActive &&
            [scene isKindOfClass:[UIWindowScene class]]) {
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            if (windowScene.windows.firstObject) {
                return windowScene.windows.firstObject;
            }
        }
    }
    return nil;
}

- (UIViewController *)rootViewController {
    return [self currentWindow].rootViewController;
}

- (UIViewController *)topViewController:(UIViewController *)controller {
    if (!controller) {
        controller = [self rootViewController];
    }
    if ([controller isKindOfClass:[UINavigationController class]]) {
        UINavigationController *nav = (UINavigationController *)controller;
        return [self topViewController:nav.visibleViewController];
    }
    if ([controller isKindOfClass:[UITabBarController class]]) {
        UITabBarController *tab = (UITabBarController *)controller;
        if (tab.selectedViewController) {
            return [self topViewController:tab.selectedViewController];
        }
    }
    if (controller.presentedViewController) {
        return [self topViewController:controller.presentedViewController];
    }
    return controller;
}


@end
