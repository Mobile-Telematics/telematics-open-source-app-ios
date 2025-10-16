//
//  GetProfileSystemResponseObject.m
//  TelematicsApp
//
//  Created by user on 20.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "GetProfileSystemResponseObject.h"

@implementation GetProfileSystemResponseObject

+ (JSONKeyMapper *)keyMapper {
    return [[JSONKeyMapper alloc] initWithModelToJSONDictionary:@{ @"firebaseId": @"firebaseid",
                                                                   @"telematicsUserId": @"telematicsuserid",
                                                                   @"instanceId": @"instanceid",
                                                                   @"simpleMode": @"simplemode"
                                                                }];
}

@end
