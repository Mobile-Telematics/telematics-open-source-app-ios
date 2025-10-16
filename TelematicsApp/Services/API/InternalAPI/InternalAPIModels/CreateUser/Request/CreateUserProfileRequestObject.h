//
//  CreateUserProfileRequestObject.h
//  TelematicsApp
//
//  Created by user on 20.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "RequestData.h"

NS_ASSUME_NONNULL_BEGIN

@interface CreateUserProfileRequestObject : RequestData

@property (nonatomic, copy) NSString *Email;
@property (nonatomic, copy) NSString *Password;

@end

NS_ASSUME_NONNULL_END
