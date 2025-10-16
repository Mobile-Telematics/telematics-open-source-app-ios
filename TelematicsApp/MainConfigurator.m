//
//  MainConfigurator.m
//  TelematicsApp
//
//  Created by DATA MOTION PTE. LTD. on 03.03.21.
//  Copyright © 2021 DATA MOTION PTE. LTD. All rights reserved.
//

#import "MainConfigurator.h"
#import <UIKit/UIKit.h>

@implementation MainConfigurator


#pragma mark - App Appearance

+ (instancetype)sharedInstance
{
    static MainConfigurator* instance = nil;
    
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[[self class] alloc] init];
    });
    return instance;
}

+ (void)setMainAppConfigurationFromPlist {
    [[MainConfigurator sharedInstance] setupWithPlist:@"MainConfigurator"];
    [[MainConfigurator sharedInstance] setCurrentconfigName:TelematicsApp_MainConfig];
}

@end
