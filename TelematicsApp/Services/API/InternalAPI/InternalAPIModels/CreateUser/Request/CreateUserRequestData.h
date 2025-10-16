//
//  CreateUserRequestData.h
//  TelematicsApp
//
//  Created by user on 20.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "RequestData.h"
#import "CreateUserProfileRequestObject.h"

NS_ASSUME_NONNULL_BEGIN

@interface CreateUserRequestData : RequestData
@property (nonatomic, copy) CreateUserProfileRequestObject<Optional>* User_Profile;

@end

NS_ASSUME_NONNULL_END
