//
//  CreateUserPersonalResponseObject.h
//  TelematicsApp
//
//  Created by user on 20.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CreateUserPersonalResponseObject : ResponseObject

@property (nonatomic, strong) NSString<Optional>* birthday;
@property (nonatomic, strong) NSString<Optional>* clientId;
@property (nonatomic, strong) NSString<Optional>* email;
@property (nonatomic, strong) NSString<Optional>* firstName;
@property (nonatomic, strong) NSString<Optional>* lastName;
@property (nonatomic, strong) NSString<Optional>* phoneNumber;
@property (nonatomic, strong) NSString<Optional>* profileImage;

@end

NS_ASSUME_NONNULL_END
