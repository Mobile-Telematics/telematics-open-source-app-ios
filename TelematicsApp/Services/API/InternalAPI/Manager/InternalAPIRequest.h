//
//  InternalAPIRequest.h
//  TelematicsApp
//
//  Created by user on 19.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "CheckAndSetPasswordRequestData.h"
#import "SignInUserRequestData.h"
#import "CreateUserRequestData.h"
#import "GetProfileRequestData.h"
#import "ResetPasswordRequestData.h"
#import "UploadPhotoRequestData.h"
#import "UpdateProfileRequestData.h"
#import "DeleteAccountRequestData.h"

NS_ASSUME_NONNULL_BEGIN

typedef void(^InternalAPIRequestCompletionBlock)(_Nullable id response, NSError* _Nullable error);

@interface InternalAPIRequest : APIRequest

+ (NSString *)xApiKey;

- (void)checkUserExist:(CheckAndSetPasswordRequestData*)checkAndSetPassword;
- (void)signInUser:(SignInUserRequestData*)signInUser;
- (void)createUser:(CreateUserRequestData*)createUser;
- (void)getProfile:(GetProfileRequestData*)getProfile;
- (void)getProfileLegacy;
- (void)resetPassword:(ResetPasswordRequestData*)resetPassword;
- (void)uploadPhoto:(UploadPhotoRequestData*)uploadPhoto;
- (void)updateProfile:(UpdateProfileRequestData*)updateProfile firebaseId:(NSString*)firebaseId;
- (void)deleteAccount:(DeleteAccountRequestData*)deleteAccount;

@end

NS_ASSUME_NONNULL_END
