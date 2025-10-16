//
//  BaseConfigurator.m
//  TelematicsApp
//
//  Created by DATA MOTION PTE. LTD. on 03.03.21.
//  Copyright © 2021 DATA MOTION PTE. LTD. All rights reserved.
//

#import "BaseConfigurator.h"
#import <UIKit/UIKit.h>

@implementation BaseConfigurator


#pragma mark - App Appearance

+ (instancetype)sharedInstance
{
    static BaseConfigurator* instance = nil;
    
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[[self class] alloc] init];
    });
    return instance;
}

+ (void)setBaseAppConfigurationFromPlist {
    [[BaseConfigurator sharedInstance] setupWithPlist:@"BaseConfigurator"];
    [[BaseConfigurator sharedInstance] setCurrentconfigName:TelematicsApp_BaseConfig];
}

@end
