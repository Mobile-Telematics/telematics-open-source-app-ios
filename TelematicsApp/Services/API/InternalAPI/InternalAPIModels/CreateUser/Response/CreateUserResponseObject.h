//
//  CreateUserResponseObject.h
//  TelematicsApp
//
//  Created by user on 20.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "CreateUserPersonalResponseObject.h"
#import "CreateUserSystemResponseObject.h"

NS_ASSUME_NONNULL_BEGIN

@interface CreateUserResponseObject : ResponseObject

@property (nonatomic, strong) CreateUserPersonalResponseObject<Optional>* personal;
@property (nonatomic, strong) CreateUserSystemResponseObject<Optional>* system;
@property (nonatomic, strong) NSString<Optional>* error;

@end

NS_ASSUME_NONNULL_END
