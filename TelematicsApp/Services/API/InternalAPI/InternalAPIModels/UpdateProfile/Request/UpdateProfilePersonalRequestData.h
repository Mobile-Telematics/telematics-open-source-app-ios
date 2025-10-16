//
//  UpdateProfilePersonalRequestData.h
//  TelematicsApp
//
//  Created by user on 24.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "RequestData.h"

NS_ASSUME_NONNULL_BEGIN

@interface UpdateProfilePersonalRequestData : RequestData

@property (nonatomic, copy) NSString<Optional> *firstName;
@property (nonatomic, copy) NSString<Optional> *lastName;
@property (nonatomic, copy) NSString<Optional> *phoneNumber;
@property (nonatomic, copy) NSString<Optional> *birthday;
@property (nonatomic, copy) NSString<Optional> *clientId;

@end

NS_ASSUME_NONNULL_END
