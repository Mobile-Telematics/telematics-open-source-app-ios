//
//  SignInUserPersonalResponseObject.m
//  TelematicsApp
//
//  Created by user on 19.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "SignInUserPersonalResponseObject.h"

@implementation SignInUserPersonalResponseObject

+ (JSONKeyMapper *)keyMapper {
    return [[JSONKeyMapper alloc] initWithModelToJSONDictionary:@{ @"birthday": @"birthday",
                                                                   @"clientId": @"clientid",
                                                                   @"email": @"email",
                                                                   @"firstName": @"first name",
                                                                   @"lastName": @"last name",
                                                                   @"phoneNumber": @"phonenumber",
                                                                   @"profileImage": @"profileimage"
                                                                }];
}

@end
