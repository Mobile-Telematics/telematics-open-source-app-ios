//
//  APIRequest.m
//  TelematicsApp
//
//  Created by DATA MOTION PTE. LTD. on 20.01.20.
//  Copyright © 2021 DATA MOTION PTE. LTD. All rights reserved.
//

#import "APIRequest.h"
#import "AFNetworking.h"
#import "AppDelegate.h"
#import <ifaddrs.h>
#import <arpa/inet.h>
#import "AppDelegate.h"
#import "DashboardResponse.h"
#import "NSString+Date.h"
#import "RefreshTokenRequestData.h"

@import AVFoundation;
@import CoreLocation;

static NSString* const kAPIRequestErrorDomain = @"APIRequestErrorDomain";

@interface APIRequest () {
}

@property (nonatomic, strong) NSMutableURLRequest* request;
@property (nonatomic, strong) NSMutableURLRequest* savedRequest;
@property (nonatomic, strong) NSURLSessionDataTask* currentOperation;
@property (nonatomic, assign) float progress;
@property (nonatomic, assign) Class responseClass;
@property (nonatomic, strong) APIRequestCompletionBlock completionBlock;
@property (nonatomic, strong) void (^progressBlock)(float);
@property int extraMainResetCounter;
@property int counter;

@end

@implementation APIRequest

- (void)dealloc {
    DDLogDebug(@"%s %@", __func__, NSStringFromClass([self class]));
}

+ (NSString *)userServiceRootURL {
    @throw [NSException exceptionWithName:@"" reason:@"Subclass APIRequest and override [userServiceRootURL] method to provide server URL" userInfo:nil];
    return nil;
}

+ (NSString *)indicatorsServiceURL {
    @throw [NSException exceptionWithName:@"" reason:@"Subclass APIRequest and override [indicatorsServiceURL] method to provide server URL" userInfo:nil];
    return nil;
}

+ (NSString *)leaderboardServiceURL {
    @throw [NSException exceptionWithName:@"" reason:@"Subclass APIRequest and override [leaderboardServiceURL] method to provide server URL" userInfo:nil];
    return nil;
}

+ (NSString *)carServiceURL {
    @throw [NSException exceptionWithName:@"" reason:@"Subclass APIRequest and override [carServiceURL] method to provide server URL" userInfo:nil];
    return nil;
}

+ (NSString *)driveCoinsServiceURL {
    @throw [NSException exceptionWithName:@"" reason:@"Subclass APIRequest and override [driveCoinsServiceURL] method to provide server URL" userInfo:nil];
    return nil;
}

+ (NSString *)contentTypePathToJson {
    @throw [NSException exceptionWithName:@"" reason:@"Subclass APIRequest and override [contentTypePathToJson] method to provide server URL" userInfo:nil];
    return nil;
}

+ (NSString *)xApiKey {
    @throw [NSException exceptionWithName:@"" reason:@"Subclass APIRequest and override [xApiKey] method to provide server URL" userInfo:nil];
    return nil;
}

+ (NSDictionary *)customRequestHeaders {
    return @{};
}

+ (AFHTTPSessionManager*)sharedHTTPSessionManager {
    static id _sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSURLSessionConfiguration *config = [NSURLSessionConfiguration defaultSessionConfiguration];
        [config setTimeoutIntervalForRequest:15];
        [config setTimeoutIntervalForResource:30];
        _sharedInstance = [[AFHTTPSessionManager alloc] initWithBaseURL:[NSURL URLWithString:[self userServiceRootURL]]
                                                   sessionConfiguration:config];
        _sharedInstance = [[AFHTTPSessionManager alloc] initWithBaseURL:[NSURL URLWithString:[self indicatorsServiceURL]]
                                                   sessionConfiguration:config];
        ((AFHTTPSessionManager*)_sharedInstance).requestSerializer = [AFJSONRequestSerializer serializer];
        ((AFHTTPSessionManager*)_sharedInstance).responseSerializer = [AFJSONResponseSerializer serializer];
    });
    return _sharedInstance;
}

+ (instancetype)requestWithDelegate:(id<APIRequestDelegate>)aDelegate {
    return [[self alloc] initWithDelegate:aDelegate];
}

+ (instancetype)requestWithCompletion:(APIRequestCompletionBlock)completion {
    return [self requestWithCompletion:completion progress:NULL];
}

+ (instancetype)requestWithCompletion:(APIRequestCompletionBlock)completion progress:(void (^)(float))progress {
    APIRequest* result = [[self alloc] initWithDelegate:(id<UIDropInteractionDelegate>)self];
    [result setCompletionBlock:completion];
    [result setProgressBlock:progress];
    return result;
}

- (AFHTTPSessionManager *)sessionManager {
    return [[self class] sharedHTTPSessionManager];
}

- (id)initWithDelegate:(id<APIRequestDelegate>)aDelegate {
    self = [super init];
    if (self) {
        self.delegate = aDelegate;
    }
    return self;
}


#pragma mark - TelematicsApp Request

- (void)performRequestWithPath:(NSString*)path responseClass:(Class)responseClass parameters:(NSDictionary*)parameters method:(NSString*)httpMethod {
    self.responseClass = responseClass;
    if (![path hasPrefix:@"http"]) {
        path = [NSString stringWithFormat:@"%@/%@", [[self class] userServiceRootURL], path];
    }
    path = [path stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    DDLogDebug(@"%s: %@ %@ , params: %@", __FUNCTION__, httpMethod, path, parameters);
    AFHTTPSessionManager *manager = [[self class] sharedHTTPSessionManager];
    NSError* error = nil;
    NSMutableURLRequest *request = [manager.requestSerializer requestWithMethod:httpMethod URLString:path parameters:parameters error:&error];
    request.timeoutInterval = 120;
    NSLog(@"req %@", request.URL.absoluteString);
    NSDictionary* customHeaders = [[self class] customRequestHeaders];
    for (NSString* key in customHeaders.allKeys) {
        [request setValue:customHeaders[key] forHTTPHeaderField:key];
    }
    [self performRequest:request withResponseClass:responseClass];
}


#pragma mark - Indicators Statistics Service

- (void)performRequestIndicatorsService:(NSString*)path responseClass:(Class)responseClass parameters:(NSDictionary*)parameters method:(NSString*)httpMethod {
    self.responseClass = responseClass;
    if (![path hasPrefix:@"http"]) {
        path = [NSString stringWithFormat:@"%@/%@", [[self class] indicatorsServiceURL], path];
    }
    path = [path stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    DDLogDebug(@"%s: %@ %@ , params: %@", __FUNCTION__, httpMethod, path, parameters);
    AFHTTPSessionManager *manager = [[self class] sharedHTTPSessionManager];
    NSError* error = nil;
    NSMutableURLRequest *request = [manager.requestSerializer requestWithMethod:httpMethod URLString:path parameters:parameters error:&error];
    NSLog(@"req %@", request.URL.absoluteString);
    NSDictionary* customHeaders = [[self class] customRequestHeaders];
    for (NSString* key in customHeaders.allKeys) {
        [request setValue:customHeaders[key] forHTTPHeaderField:key];
    }
    [self performRequest:request withResponseClass:responseClass];
}


#pragma mark - Coins/Rewarding Service

- (void)performRequestCoinsService:(NSString*)path responseClass:(Class)responseClass parameters:(NSDictionary*)parameters method:(NSString*)httpMethod {
    self.responseClass = responseClass;
    if (![path hasPrefix:@"http"]) {
        path = [NSString stringWithFormat:@"%@/%@", [[self class] driveCoinsServiceURL], path];
    }
    path = [path stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    DDLogDebug(@"%s: %@ %@ , params: %@", __FUNCTION__, httpMethod, path, parameters);
    AFHTTPSessionManager *manager = [[self class] sharedHTTPSessionManager];
    NSError* error = nil;
    NSMutableURLRequest *request = [manager.requestSerializer requestWithMethod:httpMethod URLString:path parameters:parameters error:&error];
    NSLog(@"req %@", request.URL.absoluteString);
    NSDictionary* customHeaders = [[self class] customRequestHeaders];
    for (NSString* key in customHeaders.allKeys) {
        [request setValue:customHeaders[key] forHTTPHeaderField:key];
    }
    [self performRequest:request withResponseClass:responseClass];
}


#pragma mark - Car Servive

- (void)performRequestCarService:(NSString*)path responseClass:(Class)responseClass parameters:(NSDictionary*)parameters method:(NSString*)httpMethod {
    self.responseClass = responseClass;
    if (![path hasPrefix:@"http"]) {
        path = [NSString stringWithFormat:@"%@/%@", [[self class] carServiceURL], path];
    }
    path = [path stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    DDLogDebug(@"%s: %@ %@ , params: %@", __FUNCTION__, httpMethod, path, parameters);
    AFHTTPSessionManager *manager = [[self class] sharedHTTPSessionManager];
    NSError* error = nil;
    NSMutableURLRequest *request = [manager.requestSerializer requestWithMethod:httpMethod URLString:path parameters:parameters error:&error];
    NSLog(@"req %@", request.URL.absoluteString);
    NSDictionary* customHeaders = [[self class] customRequestHeaders];
    for (NSString* key in customHeaders.allKeys) {
        [request setValue:customHeaders[key] forHTTPHeaderField:key];
    }
    [self performRequest:request withResponseClass:responseClass];
}


#pragma mark - Leaderboard Service

- (void)performRequestLeaderboardService:(NSString*)path responseClass:(Class)responseClass parameters:(NSDictionary*)parameters method:(NSString*)httpMethod {
    self.responseClass = responseClass;
    if (![path hasPrefix:@"http"]) {
        path = [NSString stringWithFormat:@"%@/%@", [[self class] leaderboardServiceURL], path];
    }
    path = [path stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    DDLogDebug(@"%s: %@ %@ , params: %@", __FUNCTION__, httpMethod, path, parameters);
    AFHTTPSessionManager *manager = [[self class] sharedHTTPSessionManager];
    NSError* error = nil;
    NSMutableURLRequest *request = [manager.requestSerializer requestWithMethod:httpMethod URLString:path parameters:parameters error:&error];
    NSLog(@"req %@", request.URL.absoluteString);
    NSDictionary* customHeaders = [[self class] customRequestHeaders];
    for (NSString* key in customHeaders.allKeys) {
        [request setValue:customHeaders[key] forHTTPHeaderField:key];
    }
    [self performRequest:request withResponseClass:responseClass];
}


#pragma mark - Request with Body

- (void)performRequestWithPathBodyObject:(NSString*)path responseClass:(Class)responseClass parameters:(NSDictionary*)parameters bodyObject:(NSDictionary*)bodyObject method:(NSString*)httpMethod {
    
    self.responseClass = responseClass;
    if (![path hasPrefix:@"http"]) {
        path = [NSString stringWithFormat:@"%@/%@", [[self class] userServiceRootURL], path];
    }
    path = [path stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    NSURL* URL = [NSURL URLWithString:path];
    NSMutableURLRequest* request = [NSMutableURLRequest requestWithURL:URL];
    request.HTTPMethod = @"POST";
    
    [request addValue:[[self class] contentTypePathToJson] forHTTPHeaderField:@"Content-Type"];
    [request addValue:[[self class] xApiKey] forHTTPHeaderField:@"X-API-KEY"];    
    request.HTTPBody = [NSJSONSerialization dataWithJSONObject:bodyObject options:kNilOptions error:NULL];
    
    [self performRequest:request withResponseClass:responseClass];
}


#pragma mark - Root Request

- (void)performRequest:(NSMutableURLRequest*)arequest withResponseClass:(Class)responseClass {
    self.request = arequest;
    
    AFHTTPSessionManager *manager = [[self class] sharedHTTPSessionManager];
    
    self.currentOperation = [manager dataTaskWithRequest:arequest uploadProgress:^(NSProgress * _Nonnull uploadProgress) {
        
    } downloadProgress:^(NSProgress * _Nonnull downloadProgress) {
        
    } completionHandler:^(NSURLResponse * _Nonnull response, id  _Nullable parsedObject, NSError * _Nullable error) {
        NSLog(@"********PARSED RESULT BACKEND>>>>>>>>>> %@", parsedObject);
        
        NSDictionary* respDict = nil;
        respDict = parsedObject;
        id responseObject;
        if (responseClass) {
            NSError* err = nil;
            responseObject = [[responseClass alloc] initWithDictionary:respDict error:&err];
        } else {
            responseObject = respDict;
        }
        
        //NOT AUTHORIZED!!! NEED REFRESH JWTOKEN
        if ((((NSHTTPURLResponse*)response).statusCode == 401) || (([responseObject isKindOfClass:[RootResponse class]]) && (((RootResponse*)responseObject).Status.intValue == 401))) {
            NSString *jwtToken = [GeneralService sharedService].jwt_token_number;
            NSString *refreshToken = [GeneralService sharedService].refresh_token_number;
            
            if (!jwtToken || !refreshToken) {
                if (self.completionBlock) {
                    self.completionBlock(responseObject, nil);
                }
                if ([self.delegate respondsToSelector:@selector(apiRequest:didLoadResult:)]) {
                    [self.delegate apiRequest:self didLoadResult:responseObject];
                }
                return;
            }
            
             [[APIClient shared] refreshTokenWithCompletion:^(NSString * _Nullable newJWTToken, NSString * _Nullable newRefreshToken) {
                if (!newJWTToken || !newRefreshToken) {
                    if (self.completionBlock) {
                        self.completionBlock(responseObject, nil);
                    }
                    if ([self.delegate respondsToSelector:@selector(apiRequest:didLoadResult:)]) {
                        [self.delegate apiRequest:self didLoadResult:responseObject];
                    }
                    return;
                }
                NSString *authToken = [NSString stringWithFormat:@"Bearer %@", newJWTToken];
                [arequest setValue:authToken forHTTPHeaderField:@"Authorization"];
                
                [[manager dataTaskWithRequest:arequest uploadProgress:^(NSProgress * _Nonnull uploadProgress) {
                    
                } downloadProgress:^(NSProgress * _Nonnull downloadProgress) {
                    
                } completionHandler:^(NSURLResponse * _Nonnull newResponse, id  _Nullable newParsedObject, NSError * _Nullable error) {
                    NSDictionary* respDict = nil;
                    respDict = newParsedObject;
                    id responseObject;
                    if (responseClass) {
                        NSError* err = nil;
                        responseObject = [[responseClass alloc] initWithDictionary:respDict error:&err];
                    } else {
                        responseObject = respDict;
                    }
                    
                    if (self.completionBlock) {
                        self.completionBlock(responseObject, nil);
                    }
                    if ([self.delegate respondsToSelector:@selector(apiRequest:didLoadResult:)]) {
                        [self.delegate apiRequest:self didLoadResult:responseObject];
                    }
                }] resume];
            }];
        } else {
            if (self.completionBlock) {
                self.completionBlock(responseObject, nil);
            }
            if ([self.delegate respondsToSelector:@selector(apiRequest:didLoadResult:)]) {
                [self.delegate apiRequest:self didLoadResult:responseObject];
            }
        }
    }];
    
    [self.currentOperation resume];
}

- (void)cancel {
    [self.currentOperation cancel];
}

- (void)returnOnInvalidParams {
    NSDictionary *userInfo = @{NSLocalizedDescriptionKey: localizeString(@"Request failed"), NSLocalizedFailureReasonErrorKey: localizeString(@"Invalid parameters")};
    NSError *error = [NSError errorWithDomain:kAPIRequestErrorDomain code:1 userInfo:userInfo];
    if (self.completionBlock) {
        self.completionBlock(nil, error);
    }
    if ([self.delegate respondsToSelector:@selector(apiRequest:didFailWithError:result:)]) {
        [self.delegate apiRequest:self didFailWithError:error result:nil];
    }
}

@end
