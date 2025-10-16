//
//  SignInUserSystemResponseObject.h
//  TelematicsApp
//
//  Created by user on 19.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface SignInUserSystemResponseObject : ResponseObject

@property (nonatomic, strong) NSString<Optional>* firebaseId;
@property (nonatomic, strong) NSString<Optional>* telematicsUserId;
@property (nonatomic, strong) NSString<Optional>* instanceId;
@property (nonatomic, strong) NSString<Optional>* accessToken;
@property (nonatomic, strong) NSString<Optional>* refreshToken;
@property (nonatomic, strong) NSNumber<Optional>* _Nullable simpleMode;

@end

NS_ASSUME_NONNULL_END
