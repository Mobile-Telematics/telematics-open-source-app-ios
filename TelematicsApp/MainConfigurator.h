//
//  MainConfigurator.h
//  TelematicsApp
//
//  Created by DATA MOTION PTE. LTD. on 03.03.21.
//  Copyright © 2021 DATA MOTION PTE. LTD. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "Helpers.h"
#import "VisibleBuildConfig.h"

#define TelematicsApp_MainConfig @"TelematicsApp_MainConfiguration"

@interface MainConfigurator : VisibleBuildConfig

//YOUR PERSONAL DATA
@property(nonatomic, strong) NSString       *xAPIKey;
@property(nonatomic, strong) NSString       *googleApiKey;
@property(nonatomic, strong) NSString       *linkSupportEmail;
@property(nonatomic, strong) NSString       *linkPrivacyPolicy;
@property(nonatomic, strong) NSString       *linkTermsOfUse;
@property(nonatomic, strong) NSString       *appStoreAppId;
@property(nonatomic, strong) NSString       *intercomApiKey;
@property(nonatomic, strong) NSString       *intercomApiId;
@property(nonatomic, strong) NSString       *muxEnvKey;

+ (instancetype)sharedInstance;

//SERVICES SETTING NOT NEED TO CHANGE
+ (void)setMainAppConfigurationFromPlist;

@end
