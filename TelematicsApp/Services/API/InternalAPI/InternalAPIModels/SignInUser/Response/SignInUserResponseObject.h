//
//  SignInUserResponseObject.h
//  TelematicsApp
//
//  Created by user on 19.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "SignInUserPersonalResponseObject.h"
#import "SignInUserSystemResponseObject.h"

NS_ASSUME_NONNULL_BEGIN

@interface SignInUserResponseObject : ResponseObject

@property (nonatomic, strong) SignInUserPersonalResponseObject<Optional>* personal;
@property (nonatomic, strong) SignInUserSystemResponseObject<Optional>* system;
@property (nonatomic, strong) NSString<Optional>* _Nullable error;

@end

NS_ASSUME_NONNULL_END
