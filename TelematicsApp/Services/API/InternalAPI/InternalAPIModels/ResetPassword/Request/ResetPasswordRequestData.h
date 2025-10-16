//
//  ResetPasswordRequestData.h
//  TelematicsApp
//
//  Created by user on 21.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "RequestData.h"

NS_ASSUME_NONNULL_BEGIN

@interface ResetPasswordRequestData : RequestData

@property (nonatomic, copy) NSString *user_email;

@end

NS_ASSUME_NONNULL_END
