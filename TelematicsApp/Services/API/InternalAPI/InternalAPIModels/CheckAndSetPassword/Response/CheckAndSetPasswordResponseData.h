//
//  CheckAndSetPasswordResponseData.h
//  TelematicsApp
//
//  Created by user on 19.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CheckAndSetPasswordResponseData: ResponseObject

@property (nonatomic) int code;
@property (nonatomic, strong) NSString<Optional>* message;
@property (nonatomic, strong) NSString<Optional>* status;

@end

NS_ASSUME_NONNULL_END
