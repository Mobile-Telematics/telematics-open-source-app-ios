//
//  GetProfileResponseObject.h
//  TelematicsApp
//
//  Created by user on 20.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "GetProfilePersonalResponseObject.h"
#import "GetProfileSystemResponseObject.h"

NS_ASSUME_NONNULL_BEGIN

@interface GetProfileResponseObject : ResponseObject

@property (nonatomic, strong) GetProfilePersonalResponseObject<Optional>* personal;
@property (nonatomic, strong) GetProfileSystemResponseObject<Optional>* system;

@end

NS_ASSUME_NONNULL_END
