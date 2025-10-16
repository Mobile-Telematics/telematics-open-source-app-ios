//
//  UpdateProfilePersonalRequestData.m
//  TelematicsApp
//
//  Created by user on 24.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "UpdateProfilePersonalRequestData.h"

@implementation UpdateProfilePersonalRequestData

+ (JSONKeyMapper *)keyMapper {
    return [[JSONKeyMapper alloc] initWithModelToJSONDictionary:@{ @"firstName": @"firstname",
                                                                   @"lastName": @"lastname",
                                                                   @"phoneNumber": @"phonenumber",
                                                                   @"birthday": @"birthday",
                                                                   @"clientId": @"clientid"
                                                                }];
}

@end
