//
//  CreateUserSystemResponseObject.h
//  TelematicsApp
//
//  Created by user on 20.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CreateUserSystemResponseObject : ResponseObject

@property (nonatomic, strong) NSString<Optional>* accessToken;
@property (nonatomic, strong) NSString<Optional>* appId;
@property (nonatomic, strong) NSString<Optional>* appName;
@property (nonatomic, strong) NSString<Optional>* companyId;
@property (nonatomic, strong) NSString<Optional>* companyName;
@property (nonatomic, strong) NSString<Optional>* customId;
@property (nonatomic, strong) NSString<Optional>* firebaseId;
@property (nonatomic, strong) NSString<Optional>* instanceId;
@property (nonatomic, strong) NSString<Optional>* instanceName;
@property (nonatomic, strong) NSString<Optional>* refreshToken;
@property (nonatomic, strong) NSString<Optional>* telematicsUserId;
@property (nonatomic, strong) NSNumber<Optional>* _Nullable simpleMode;

@end

NS_ASSUME_NONNULL_END
