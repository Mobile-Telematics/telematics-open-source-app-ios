//
//  GetProfileRequestData.h
//  TelematicsApp
//
//  Created by user on 20.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "RequestData.h"

NS_ASSUME_NONNULL_BEGIN

@interface GetProfileRequestData : RequestData

@property (nonatomic, copy) NSString* firebaseId;

@end

NS_ASSUME_NONNULL_END
