//
//  CreateUserPersonalResponseObject.m
//  TelematicsApp
//
//  Created by user on 20.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "CreateUserPersonalResponseObject.h"

@implementation CreateUserPersonalResponseObject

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
