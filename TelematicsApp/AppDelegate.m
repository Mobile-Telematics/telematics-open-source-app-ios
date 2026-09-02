//
//  AppDelegate.m
//  TelematicsApp
//
//  Created by DATA MOTION PTE. LTD. on 09.06.21.
//  Copyright © 2021 DATA MOTION PTE. LTD. All rights reserved.
//

#import "AppDelegate.h"
#import "CoreDataCoordinator.h"
#import <MagicalRecord/MagicalRecord.h>
#import "Helpers.h"
#import <AdSupport/AdSupport.h>
#import <GoogleMaps/GoogleMaps.h>
@import GooglePlaces;
@import Intercom;

static NSString * const kRecipesStoreName = @"Model.sqlite";

@interface AppDelegate () <RPAccuracyAuthorizationDelegate, RPLowPowerModeDelegate>
@end


@implementation AppDelegate

- (UIStatusBarStyle)preferredStatusBarStyle {
    return UIStatusBarStyleLightContent;
}

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
        
    //SETUP APP GENERAL CONFIGURATOR.PLIST WITH SETTINGS
    [BaseConfigurator setBaseAppConfigurationFromPlist];
    [MainConfigurator setMainAppConfigurationFromPlist];
    
    [[GeneralService sharedService] loadCredentials];
    
    //CREATE COREDATA MODEL
    [MagicalRecord setupCoreDataStackWithStoreNamed:kRecipesStoreName];
    if (![defaults_object(@"TelematicsAppShouldMigrateCoreDataV10") boolValue]) {
        [TelematicsAppModel MR_deleteAllMatchingPredicate:[NSPredicate predicateWithFormat:@"current_user == 1"]];
        [TelematicsLeaderboardModel MR_deleteAllMatchingPredicate:[NSPredicate predicateWithFormat:@"leaderboard_user == 1"]];
        
        [MagicalRecord setupCoreDataStackWithAutoMigratingSqliteStoreNamed:kRecipesStoreName];
        defaults_set_object(@"TelematicsAppShouldMigrateCoreDataV10", @(YES));
    }
    
    //YOUR OWN GOOGLE MAPS KEYS FOR AUTO DETECTING USER LOCATION FOR PROFILE ADDRESS TEXTFIELD
    [GMSServices provideAPIKey:[MainConfigurator sharedInstance].googleApiKey];
    [GMSPlacesClient provideAPIKey:[MainConfigurator sharedInstance].googleApiKey];
    
    [Intercom setApiKey:[MainConfigurator sharedInstance].intercomApiKey
               forAppId:[MainConfigurator sharedInstance].intercomApiId];
        
    //TELEMATICS SDK INITIALIZATION
    [RPEntry initializeSDK];
    [RPEntry instance].lowPowerModeDelegate = self;
    [RPEntry instance].accuracyAuthorizationDelegate = self;
    [[RPEntry instance] setApiLanguageWithApiLanguage:RPApiLanguageEnglish];
    
    if (PreferencesService.shared.hasRunBefore220 == NO) {
        [[RPEntry instance] setAccidentDetectionEnabled:YES];
        [[RPEntry instance] setAccidentDetectionSensitivityWithSensitivity:RPAccidentDetectionSensitivityNormal];
        PreferencesService.shared.hasRunBefore220 = YES;
    }
    
    if ([GeneralService sharedService].device_token_number.length > 0) {
        [[RPEntry instance] setDeviceIDWithDeviceId:[GeneralService sharedService].device_token_number
                                              error:nil];
        
        TelematicsRecordMode trackingMode = [PreferencesService shared].telematicsRecordMode;
        BOOL shiftModeActivated = [PreferencesService shared].telematicsShiftModeActivated;
        
        switch (trackingMode) {
            case TelematicsRecordModeDisabled:
                [[RPEntry instance] setDisableTrackingWithDisableTracking:YES];
                [[RPEntry instance] setEnableSdk:NO];
                break;
            case TelematicsRecordModeShiftMode:
                [[RPEntry instance] setEnableSdk:shiftModeActivated];
                [[RPEntry instance] setDisableTrackingWithDisableTracking:!shiftModeActivated];
                break;
            case TelematicsRecordModeOnDemand:
                [[RPEntry instance] setEnableSdk:YES];
                [[RPEntry instance] stopTracking];
                [[RPEntry instance] setDisableTrackingWithDisableTracking:YES];
                break;
            case TelematicsRecordModeAlwaysOn:
                [[RPEntry instance] setEnableSdk:YES];
                [[RPEntry instance] setDisableTrackingWithDisableTracking:NO];
                break;
        }
    } else {
        [[RPEntry instance] setDisableTrackingWithDisableTracking:YES];
        [[RPEntry instance] logout];
    }
        
    [[RPEntry instance] application:application didFinishLaunchingWithOptions:launchOptions];
    
    return YES;
}

- (void)application:(UIApplication *)application handleEventsForBackgroundURLSession:(NSString *)identifier completionHandler:(void (^)(void))completionHandler {
    [[RPEntry instance] application:application handleEventsForBackgroundURLSession:identifier completionHandler:completionHandler];
}

- (void)applicationDidReceiveMemoryWarning:(UIApplication *)application {
    [[RPEntry instance] applicationDidReceiveMemoryWarning:application];
}

- (void)applicationWillTerminate:(UIApplication *)application {
    [[RPEntry instance] applicationWillTerminate:application];
}

#pragma mark - Accuracy and Low power Telematics SDK

- (void)wrongAccuracyAuthorization {
    //SDK NEEDED LOCATION ALWAYS
    UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
    content.title = localizeString(@"Precise Location is off");
    content.body = [NSString stringWithFormat:@"%@", localizeString(@"Your trips may be not recorded. Please, follow to App Settings=>Location=>Precise Location")];
    UNTimeIntervalNotificationTrigger *trigger = [UNTimeIntervalNotificationTrigger triggerWithTimeInterval:1 repeats:NO];
    UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:@"overspeed" content:content trigger:trigger];

    [[UNUserNotificationCenter currentNotificationCenter] addNotificationRequest:request withCompletionHandler:nil];
}

- (void)lowPowerMode:(BOOL)state {
    //SDK NEEDED NOT LOWER POWER MODE ON IOS FOR BEST TRIPS
    if (state) {
        UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
        content.title = localizeString(@"Low Power Mode");
        content.body = [NSString stringWithFormat:@"%@", localizeString(@"Your trips may be not recorded. Please, follow to Settings=>Battery=>Low Power")];
        UNTimeIntervalNotificationTrigger *trigger = [UNTimeIntervalNotificationTrigger triggerWithTimeInterval:1 repeats:NO];
        UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:@"overspeed" content:content trigger:trigger];

        [[UNUserNotificationCenter currentNotificationCenter] addNotificationRequest:request withCompletionHandler:nil];
    }
}


#pragma mark - Push

- (void)application:(UIApplication *)application didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken {
    [Intercom setDeviceToken:deviceToken failure:^(NSError * _Nullable error) {
        NSLog(@"intercom set device token with error: %@", error.debugDescription);
    }];
}

- (void)application:(UIApplication *)application didReceiveRemoteNotification:(nonnull NSDictionary *)userInfo fetchCompletionHandler:(nonnull void (^)(UIBackgroundFetchResult))completionHandler {
    //PUSH RESPONSE SERVICE
    [self pushReceived:userInfo openImmediately:NO handled:^{
        BOOL state = [UIApplication sharedApplication].applicationState;
        BOOL openNow = (state == UIApplicationStateInactive);
        [self pushReceived:userInfo openImmediately:openNow handled:nil];
        completionHandler(UIBackgroundFetchResultNewData);
    }];
}

- (void)userNotificationCenter:(UNUserNotificationCenter *)center openSettingsForNotification:(UNNotification *)notification {
    NSLog(@"Open notification settings screen in app");
}

- (void)pushReceived:(NSDictionary*)userInfo openImmediately:(BOOL)open handled:(void(^)(void))handledBlock {
    //NSError* error = nil;
    //PUSH RECEIVED
}

- (void)userNotificationCenter:(UNUserNotificationCenter *)center
       willPresentNotification:(UNNotification *)notification
         withCompletionHandler:(void (^)(UNNotificationPresentationOptions))completionHandler {
    NSDictionary *userInfo = notification.request.content.userInfo;
    NSLog(@"%@", userInfo);
    BOOL state = [UIApplication sharedApplication].applicationState;
    BOOL openNow = (state == UIApplicationStateInactive);
    [self pushReceived:userInfo openImmediately:openNow handled:nil];
    completionHandler(UNNotificationPresentationOptionNone);
}

- (void)userNotificationCenter:(UNUserNotificationCenter *)center didReceiveNotificationResponse:(UNNotificationResponse *)response withCompletionHandler:(void(^)(void))completionHandler {
    NSDictionary *userInfo = response.notification.request.content.userInfo;
    [self pushReceived:userInfo openImmediately:NO handled:nil];
    completionHandler();
}

- (void)application:(UIApplication *)application didFailToRegisterForRemoteNotificationsWithError:(NSError *)error {
    //
}

#pragma mark - UISceneSession lifecycle


- (UISceneConfiguration *)application:(UIApplication *)application configurationForConnectingSceneSession:(UISceneSession *)connectingSceneSession options:(UISceneConnectionOptions *)options {
    // Called when a new scene session is being created.
    // Use this method to select a configuration to create the new scene with.
    return [[UISceneConfiguration alloc] initWithName:@"Default Configuration" sessionRole:connectingSceneSession.role];
}


- (void)application:(UIApplication *)application didDiscardSceneSessions:(NSSet<UISceneSession *> *)sceneSessions {
    // Called when the user discards a scene session.
    // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
    // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
}

@end
