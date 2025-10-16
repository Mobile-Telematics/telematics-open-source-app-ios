//
//  BaseConfigurator.h
//  TelematicsApp
//
//  Created by DATA MOTION PTE. LTD. on 03.03.21.
//  Copyright © 2021 DATA MOTION PTE. LTD. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "Helpers.h"
#import "VisibleBuildConfig.h"

#define TelematicsApp_BaseConfig @"TelematicsApp_BaseConfiguration"

@interface BaseConfigurator : VisibleBuildConfig

//URL
@property(nonatomic, strong) NSString       *userServiceRootURL;

@property(nonatomic, strong) NSString       *indicatorsServiceURL;
@property(nonatomic, strong) NSString       *leaderboardServiceURL;
@property(nonatomic, strong) NSString       *carServiceURL;
@property(nonatomic, strong) NSString       *driveCoinsServiceURL;

//GOOGLE KEY IF NEEDED
@property(nonatomic, strong) NSString       *googleApiKey;

//LINKS FOR YPUR APP
@property(nonatomic, strong) NSString       *linkHowItWorks;
@property(nonatomic, strong) NSString       *telematicsSettingsOS12;
@property(nonatomic, strong) NSString       *telematicsSettingsOS13;

//IMAGES FOR APP BACKGROUND SEE ASSETS FOLDER
@property(nonatomic, strong) NSString       *mainBackgroundImg;
@property(nonatomic, strong) NSString       *additionalBackgroundImg;

//APP LOGO FOR LOGIN SCREENS
@property(nonatomic, strong) NSString       *mainLogoColor;
@property(nonatomic, strong) NSString       *mainLogoClear;

//ENABLE ELM OBD BLUETTOTH DEVICES - DEFAULT NO
@property(nonatomic, assign) BOOL           sdkEnableELM;

//MAIN TAB BAR NUMBER IN APP - IT FIRST FOR APP RUNNING. CONFIG THIS IN Configuration.plist
@property(nonatomic, strong) NSNumber       *mainTabBarNumber;

//YOU CAN SETUP TABS HOW YOU WANT IN Configuration.plist
@property(nonatomic, strong) NSNumber       *dashboardTabBarNumber; //0
@property(nonatomic, strong) NSNumber       *feedTabBarNumber; //1
@property(nonatomic, strong) NSNumber       *leaderboardTabBarNumber; //2
@property(nonatomic, strong) NSNumber       *rewardsTabBarNumber; // 3
@property(nonatomic, strong) NSNumber       *profileTabBarNumber; // 4

//DISTANSE FOR OUR SERVICES FOR FIRS SCORING & STATISTIC - BY DEFAULT 10 km
@property(nonatomic, strong) NSNumber       *needUserDriveDistanceForScoringKm;

//FEED SCREEN - NEED SWIPE AND SHOW DELETING BUTTON
@property(nonatomic, assign) BOOL           needTripsDeleting;

//BOOL 0/1 IF YOU NEED BY DEFAULT ALL IN MILES (NOT KILOMETERS) - BY DEFAULT 0
@property(nonatomic, assign) BOOL           needDistanceInMiles;

//BOOL 0/1 IF YOU NEED BY DEFAULT ALL IN AM/PM TIME FORMAT - BY DEFAULT 0
@property(nonatomic, assign) BOOL           needAmPmTime;

//TRIP DETAILS SCREEN ON MAP EVENTS - REVIEW BUTTON FOR STATISTIC EVENTS ACCELERATION/BRAKING/CORNERING
@property(nonatomic, assign) BOOL           needEventsReviewButton;

//DASHBOARD
@property(nonatomic, assign) BOOL           enableDashboardTripRecordingMode;
@property(nonatomic, assign) BOOL           enableDashboardStatistics;
@property(nonatomic, assign) BOOL           enableDashboardVideo;
@property(nonatomic, assign) BOOL           enableDashboardScoreTrend;
@property(nonatomic, assign) BOOL           enableDashboardAnnualSummary;
@property(nonatomic, assign) BOOL           enableDashboardEcoScore;
@property(nonatomic, assign) BOOL           enableDashboardLastTrip;
@property(nonatomic, assign) BOOL           enableDashboardDrivingStrakes;
@property(nonatomic, assign) BOOL           enableDashboardLeaderboard;

+ (instancetype)sharedInstance;

//SERVICES SETTING NOT NEED TO CHANGE
+ (void)setBaseAppConfigurationFromPlist;

@end
