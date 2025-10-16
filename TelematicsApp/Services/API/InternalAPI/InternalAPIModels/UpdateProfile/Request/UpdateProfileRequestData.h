//
//  UpdateProfileRequestData.h
//  TelematicsApp
//
//  Created by user on 24.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "RequestData.h"
#import "UpdateProfilePersonalRequestData.h"

NS_ASSUME_NONNULL_BEGIN

@interface UpdateProfileRequestData : RequestData

@property (nonatomic, copy) UpdateProfilePersonalRequestData<Optional>* personal;

@end

NS_ASSUME_NONNULL_END
