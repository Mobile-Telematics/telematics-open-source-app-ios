//
//  SignInUserSystemResponseObject.m
//  TelematicsApp
//
//  Created by user on 19.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "SignInUserSystemResponseObject.h"

@implementation SignInUserSystemResponseObject

+ (JSONKeyMapper *)keyMapper {
    return [[JSONKeyMapper alloc] initWithModelToJSONDictionary:@{ @"firebaseId": @"firebaseid",
                                                                   @"telematicsUserId": @"telematicsuserid",
                                                                   @"instanceId": @"instanceid",
                                                                   @"accessToken": @"accesstoken",
                                                                   @"refreshToken": @"refreshtoken",
                                                                   @"simpleMode": @"simplemode"
                                                                }];
}

@end
