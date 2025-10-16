//
//  CreateUserSystemResponseObject.m
//  TelematicsApp
//
//  Created by user on 20.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "CreateUserSystemResponseObject.h"

@implementation CreateUserSystemResponseObject

+ (JSONKeyMapper *)keyMapper {
    return [[JSONKeyMapper alloc] initWithModelToJSONDictionary:@{ @"accessToken": @"accesstoken",
                                                                   @"appId": @"appid",
                                                                   @"appName": @"appname",
                                                                   @"companyId": @"companyid",
                                                                   @"companyName": @"companyname",
                                                                   @"customId": @"customid",
                                                                   @"firebaseId": @"firebaseid",
                                                                   @"instanceId": @"instanceid",
                                                                   @"instanceName": @"instancename",
                                                                   @"refreshToken": @"refreshtoken",
                                                                   @"telematicsUserId": @"telematicsuserid",
                                                                   @"simpleMode": @"simplemode"
                                                                }];
}

@end
