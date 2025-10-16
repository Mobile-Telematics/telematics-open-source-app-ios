//
//  UpdateProfileResponseObject.h
//  TelematicsApp
//
//  Created by user on 24.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface UpdateProfileResponseObject : ResponseObject

@property (nonatomic, copy) NSString<Optional>* message;
@property (nonatomic, copy) NSString<Optional>* error;

@end

NS_ASSUME_NONNULL_END
