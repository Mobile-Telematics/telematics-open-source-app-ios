//
//  InternalAPIRequest.m
//  TelematicsApp
//
//  Created by user on 19.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "InternalAPIRequest.h"
#import "AFNetworking.h"
#import "CheckAndSetPasswordResponseData.h"
#import "SignInUserResponseObject.h"
#import "CreateUserResponseObject.h"
#import "GetProfileResponseObject.h"
#import "ResetPasswordResponseObject.h"
#import "UploadPhotoResponseObject.h"
#import "UpdateProfileResponseObject.h"
#import "DeleteAccountResponseObject.h"
#import "RefreshTokenRequestData.h"
#import "MainApiRequest.h"

@interface InternalAPIRequest () {
}
@property (nonatomic, strong) InternalAPIRequestCompletionBlock completionBlock;

@end

@implementation InternalAPIRequest

//INTERNAL URL FROM CONFIGURATION.PLIST
+ (NSString *)internalRootURL {
    return @"https://opensource.telematicssdk.com/";
}

//INTERNAL URL FOR VIDEO
+ (NSString *)internalAPIURL {
    return @"https://extras.telematicssdk.com/api/";
}

//INTERNAL X-API-KEY
+ (NSString *)xApiKey {
    return [MainConfigurator sharedInstance].xAPIKey;
}

+ (NSDictionary<NSString *, NSString *> *)basicJSONHeaders {
    NSDictionary *infoDictionary = [[NSBundle mainBundle]infoDictionary];
    NSString *version = infoDictionary[@"CFBundleShortVersionString"];
    
    NSDictionary* headers = @{
        @"X-API-KEY": [InternalAPIRequest xApiKey],
        @"Content-Type": @"application/json",
        @"User-Agent": [[NSBundle mainBundle] bundleIdentifier],
        @"ClientPlatform": @"IOS",
        @"ClientVersion": version
    };
    return headers;
}

+ (NSDictionary<NSString *, NSString *> *)basicBoundaryHeaders {
    NSDictionary *infoDictionary = [[NSBundle mainBundle]infoDictionary];
    NSString *version = infoDictionary[@"CFBundleShortVersionString"];
    
    NSDictionary* headers = @{
        @"X-API-KEY": [InternalAPIRequest xApiKey],
        @"User-Agent": [[NSBundle mainBundle] bundleIdentifier],
        @"ClientPlatform": @"IOS",
        @"ClientVersion": version
    };
    return headers;
}

+ (instancetype)requestNternalWithCompletion:(InternalAPIRequestCompletionBlock)completion {
    InternalAPIRequest* result = [[self alloc] initWithDelegate:(id<UIDropInteractionDelegate>)self];
    [result setCompletionBlock:completion];
    return result;
}

- (void)checkUserExist:(CheckAndSetPasswordRequestData*)checkAndSetPassword {
    NSDictionary* params = [checkAndSetPassword paramsDictionary];
    
    NSString *path = [NSString stringWithFormat:@"%@mobileapp/v1/check_and_set_password", [InternalAPIRequest internalRootURL]];
    [self request:path
    responseClass:[CheckAndSetPasswordResponseData class]
       parameters:nil
needAuthorization:NO
       bodyObject:params
           method:POST];
}

- (void)signInUser:(SignInUserRequestData*)signInUser {
    NSDictionary* params = [signInUser paramsDictionary];
    
    NSString *path = [NSString stringWithFormat:@"%@mobileapp/v1/signin", [InternalAPIRequest internalRootURL]];
    [self request:path
    responseClass:[SignInUserResponseObject class]
       parameters:nil
needAuthorization:NO
       bodyObject:params
           method:POST];
}

- (void)createUser:(CreateUserRequestData*)createUser {
    NSDictionary* params = [createUser paramsDictionary];
    
    NSString *path = [NSString stringWithFormat:@"%@mobileapp/v1/signup", [InternalAPIRequest internalRootURL]];
    [self request:path
    responseClass:[CreateUserResponseObject class]
       parameters:nil
needAuthorization:NO
       bodyObject:params
           method:POST];
}

- (void)getProfile:(GetProfileRequestData*)getProfile {
    NSString *additionalPath = [NSString stringWithFormat:@"mobileapp/v1/user/%@/profile", getProfile.firebaseId];
    NSString *path = [NSString stringWithFormat:@"%@%@", [InternalAPIRequest internalRootURL], additionalPath];
    
    [self request:path
    responseClass:[GetProfileResponseObject class]
       parameters:nil
needAuthorization:YES
       bodyObject:nil
           method:GET];
}

- (void)getProfileLegacy {
    NSString *additionalPath = [NSString stringWithFormat:@"mobileapp/v1/user/profile/legacy"];
    NSString *path = [NSString stringWithFormat:@"%@%@", [InternalAPIRequest internalRootURL], additionalPath];
    
    [self request:path
    responseClass:[GetProfileResponseObject class]
       parameters:nil
needAuthorization:YES
       bodyObject:nil
           method:GET];
}

- (void)resetPassword:(ResetPasswordRequestData*)resetPassword {
    NSDictionary* params = [resetPassword paramsDictionary];
    
    NSString *path = [NSString stringWithFormat:@"%@mobileapp/v1/reset_password", [InternalAPIRequest internalRootURL]];
    [self request:path
    responseClass:[ResetPasswordResponseObject class]
       parameters:nil
needAuthorization:NO
       bodyObject:params
           method:POST];
}

- (void)uploadPhoto:(UploadPhotoRequestData*)uploadPhoto {
    NSString *path = [NSString stringWithFormat:@"%@mobileapp/v1/user/upload-photo", [InternalAPIRequest internalRootURL]];
    
    [self requestWithBoundary:path
                responseClass:[UploadPhotoResponseObject class]
                   bodyObject:uploadPhoto.imageData
            needAuthorization:YES
                          uid:uploadPhoto.uid
                       method:POST];
}

- (void)updateProfile:(UpdateProfileRequestData*)updateProfile firebaseId:(NSString*)firebaseId {
    NSString *additionalPath = [NSString stringWithFormat:@"mobileapp/v1/user/%@/profile", firebaseId];
    NSString *path = [NSString stringWithFormat:@"%@%@", [InternalAPIRequest internalRootURL], additionalPath];
    NSDictionary* params = [updateProfile paramsDictionary];
    
    [self request:path
    responseClass:[UpdateProfileResponseObject class]
       parameters:nil
needAuthorization:YES
       bodyObject:params
           method:PUT];
}

- (void)deleteAccount:(DeleteAccountRequestData*)deleteAccount {
    NSString * additionalPath = [NSString stringWithFormat:@"mobileapp/v1/user/%@", deleteAccount.firebaseId];
    NSString *path = [NSString stringWithFormat:@"%@%@", [InternalAPIRequest internalRootURL], additionalPath];
    
    [self request:path
    responseClass:[DeleteAccountResponseObject class]
       parameters:nil
needAuthorization:YES
       bodyObject:nil
           method:DELETE];
}

- (void)request:(NSString*)path
  responseClass:(Class)responseClass
     parameters:(NSDictionary*)parameters
needAuthorization:(BOOL)needAuthorization
     bodyObject:(NSDictionary*)bodyObject
         method:(NSString*)httpMethod {
    NSURLSessionConfiguration *config = [NSURLSessionConfiguration defaultSessionConfiguration];
    [config setTimeoutIntervalForRequest:15];
    [config setTimeoutIntervalForResource:30];
    AFHTTPSessionManager *manager = [[AFHTTPSessionManager alloc] initWithSessionConfiguration:config];
    NSURL* URL = [NSURL URLWithString: path];
    NSMutableURLRequest* request = [NSMutableURLRequest requestWithURL: URL];
    request.HTTPMethod = httpMethod;

    [request setAllHTTPHeaderFields:[InternalAPIRequest basicJSONHeaders]];
    if (needAuthorization) {
        if ([GeneralService sharedService].jwt_token_number) {
            NSString *authToken = [NSString stringWithFormat:@"Bearer %@", [GeneralService sharedService].jwt_token_number];
            [request setValue:authToken forHTTPHeaderField:@"Authorization"];
        }
    }
    
    if (bodyObject != nil) {
        request.HTTPBody = [NSJSONSerialization dataWithJSONObject:bodyObject options:kNilOptions error:NULL];
    }
    
    NSURLSessionDataTask* operation = [manager dataTaskWithRequest:request uploadProgress:^(NSProgress * _Nonnull uploadProgress) {
        
    } downloadProgress:^(NSProgress * _Nonnull downloadProgress) {
        
    } completionHandler:^(NSURLResponse * _Nonnull response, id  _Nullable parsedObject, NSError * _Nullable error) {
        NSLog(@"JSON: %@", parsedObject);
  
        if (((NSHTTPURLResponse*)response).statusCode == 401) {
            NSString *jwtToken = [GeneralService sharedService].jwt_token_number;
            NSString *refreshToken = [GeneralService sharedService].refresh_token_number;
            
            if (!jwtToken || !refreshToken) {
                id responseObject;
                if (responseClass) {
                    NSError* err = nil;
                    responseObject = [[responseClass alloc] initWithDictionary:parsedObject error:&err];
                } else {
                    responseObject = parsedObject;
                }
                if (self.completionBlock) {
                    self.completionBlock(responseObject, error);
                }
                return;
            }
            
            [[APIClient shared] refreshTokenWithCompletion:^(NSString * _Nullable newJWTToken, NSString * _Nullable newRefreshToken) {
                if (!newJWTToken || !newRefreshToken) {
                    id responseObject;
                    if (responseClass) {
                        NSError* err = nil;
                        responseObject = [[responseClass alloc] initWithDictionary:parsedObject error:&err];
                    } else {
                        responseObject = parsedObject;
                    }
                    if (self.completionBlock) {
                        self.completionBlock(responseObject, error);
                    }
                    return;
                }
                                
                NSString *authToken = [NSString stringWithFormat:@"Bearer %@", newJWTToken];
                [request setValue:authToken forHTTPHeaderField:@"Authorization"];
                
                [[manager dataTaskWithRequest:request uploadProgress:^(NSProgress * _Nonnull uploadProgress) {
                    
                } downloadProgress:^(NSProgress * _Nonnull downloadProgress) {
                    
                } completionHandler:^(NSURLResponse * _Nonnull newResponse, id  _Nullable newParsedObject, NSError * _Nullable error) {                    
                    id newResponseObject;
                    if (responseClass) {
                        NSError* err = nil;
                        newResponseObject = [[responseClass alloc] initWithDictionary:newParsedObject error:&err];
                    } else {
                        newResponseObject = newParsedObject;
                    }
                    if (self.completionBlock) {
                        self.completionBlock(newResponseObject, error);
                    }
                }] resume];
            }];
        } else {
            id responseObject;
            if (responseClass) {
                NSError* err = nil;
                responseObject = [[responseClass alloc] initWithDictionary:parsedObject error:&err];
            } else {
                responseObject = parsedObject;
            }
            if (self.completionBlock) {
                self.completionBlock(responseObject, error);
            }
        }
    }];
    
    [operation resume];
}

- (void)requestWithBoundary:(NSString*)path
              responseClass:(Class)responseClass
                 bodyObject:(NSData*)bodyObject
          needAuthorization:(BOOL)needAuthorization
                        uid:(NSString* )uid
                     method:(NSString*)httpMethod {
    NSURLSessionConfiguration *config = [NSURLSessionConfiguration defaultSessionConfiguration];
    [config setTimeoutIntervalForRequest:15];
    [config setTimeoutIntervalForResource:30];
    AFHTTPSessionManager *manager = [[AFHTTPSessionManager alloc] initWithSessionConfiguration:config];
    
    NSURL* URL = [NSURL URLWithString: path];
    NSMutableURLRequest *request = [[NSMutableURLRequest alloc] initWithURL:URL];
    [request setCachePolicy:NSURLRequestReloadIgnoringLocalCacheData];
    [request setHTTPShouldHandleCookies:NO];
    [request setTimeoutInterval:60];
    [request setHTTPMethod:@"POST"];
    
    [request setAllHTTPHeaderFields:[InternalAPIRequest basicBoundaryHeaders]];
    
    if (needAuthorization) {
        if ([GeneralService sharedService].jwt_token_number) {
            NSString *authToken = [NSString stringWithFormat:@"Bearer %@", [GeneralService sharedService].jwt_token_number];
            [request setValue:authToken forHTTPHeaderField:@"Authorization"];
        }
    }
    
    NSString *boundary = [self generateBoundaryString];
    
    // set Content-Type in HTTP header
    NSString *contentType = [NSString stringWithFormat:@"multipart/form-data; boundary=%@", boundary];
    [request setValue:contentType forHTTPHeaderField: @"Content-Type"];
    
    // post body
    NSMutableData *body = [NSMutableData data];
    
    // add params (all params are strings)
    [body appendData:[[NSString stringWithFormat:@"--%@\r\n", boundary] dataUsingEncoding:NSUTF8StringEncoding]];
    [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=%@\r\n\r\n", @"uid"] dataUsingEncoding:NSUTF8StringEncoding]];
    [body appendData:[[NSString stringWithFormat:@"%@\r\n", uid] dataUsingEncoding:NSUTF8StringEncoding]];
    
    // add image data
    if (bodyObject) {
        [body appendData:[[NSString stringWithFormat:@"--%@\r\n", boundary] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=%@; filename=imageName.jpg\r\n", @"image"] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[@"Content-Type: image/jpeg\r\n\r\n" dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:bodyObject];
        [body appendData:[[NSString stringWithFormat:@"\r\n"] dataUsingEncoding:NSUTF8StringEncoding]];
    }
    
    [body appendData:[[NSString stringWithFormat:@"--%@--\r\n", boundary] dataUsingEncoding:NSUTF8StringEncoding]];
    
    // setting the body of the post to the reqeust
    [request setHTTPBody:body];
        
        // set the content-length
    NSString *postLength = [NSString stringWithFormat:@"%lu", (unsigned long)[body length]];
        [request setValue:postLength forHTTPHeaderField:@"Content-Length"];
    
    NSURLSessionDataTask* operation = [manager dataTaskWithRequest:request uploadProgress:^(NSProgress * _Nonnull uploadProgress) {
        
    } downloadProgress:^(NSProgress * _Nonnull downloadProgress) {
        
    } completionHandler:^(NSURLResponse * _Nonnull response, id  _Nullable parsedObject, NSError * _Nullable error) {
        NSLog(@"JSON: %@", parsedObject);
        
        if (((NSHTTPURLResponse*)response).statusCode == 401) {
            NSString *jwtToken = [GeneralService sharedService].jwt_token_number;
            NSString *refreshToken = [GeneralService sharedService].refresh_token_number;
            
            if (!jwtToken || !refreshToken) {
                id responseObject;
                if (responseClass) {
                    NSError* err = nil;
                    responseObject = [[responseClass alloc] initWithDictionary:parsedObject error:&err];
                } else {
                    responseObject = parsedObject;
                }
                if (self.completionBlock) {
                    self.completionBlock(responseObject, error);
                }
                return;
            }
            
            [[APIClient shared] refreshTokenWithCompletion:^(NSString * _Nullable newJWTToken, NSString * _Nullable newRefreshToken) {
                if (!newJWTToken || !newRefreshToken) {
                    id responseObject;
                    if (responseClass) {
                        NSError* err = nil;
                        responseObject = [[responseClass alloc] initWithDictionary:parsedObject error:&err];
                    } else {
                        responseObject = parsedObject;
                    }
                    if (self.completionBlock) {
                        self.completionBlock(responseObject, error);
                    }
                    return;
                }
                NSString *authToken = [NSString stringWithFormat:@"Bearer %@", newJWTToken];
                [request setValue:authToken forHTTPHeaderField:@"Authorization"];
                
                [[manager dataTaskWithRequest:request uploadProgress:^(NSProgress * _Nonnull uploadProgress) {
                    
                } downloadProgress:^(NSProgress * _Nonnull downloadProgress) {
                    
                } completionHandler:^(NSURLResponse * _Nonnull newResponse, id  _Nullable newParsedObject, NSError * _Nullable error) {
                    id newResponseObject;
                    if (responseClass) {
                        NSError* err = nil;
                        newResponseObject = [[responseClass alloc] initWithDictionary:newParsedObject error:&err];
                    } else {
                        newResponseObject = newParsedObject;
                    }
                    if (self.completionBlock) {
                        self.completionBlock(newResponseObject, error);
                    }
                }] resume];
            }];
        } else {
            id responseObject;
            if (responseClass) {
                NSError* err = nil;
                responseObject = [[responseClass alloc] initWithDictionary:parsedObject error:&err];
            } else {
                responseObject = parsedObject;
            }
            if (self.completionBlock) {
                self.completionBlock(responseObject, error);
            }
        }
    }];
    
    [operation resume];
}

- (NSString *)generateBoundaryString {
    return [NSString stringWithFormat:@"%@", [[NSUUID UUID] UUIDString]];
}

@end
