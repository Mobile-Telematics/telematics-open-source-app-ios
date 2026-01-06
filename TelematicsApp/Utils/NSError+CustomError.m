//
//  NSError+CustomError.m
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 19/09/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "NSError+CustomError.h"

@implementation NSError (CustomError)

+ (instancetype)errorWithCode:(NSInteger)code {
    NSString *domain = @"com.damoov.opensource.error";
    NSString *localizedDescription = [self descriptionForCode:code];
    NSDictionary *userInfo = @{NSLocalizedDescriptionKey: localizedDescription};

    return [NSError errorWithDomain:domain code:code userInfo:userInfo];
}

+ (NSString *)descriptionForCode:(NSInteger)code {
    switch (code) {
        case 400:
            return @"Bad Request";
        case 401:
            return @"Unauthorized";
        case 403:
            return @"Forbidden";
        case 404:
            return @"Not Found";
        case 500:
            return @"Internal Server Error";
        case 502:
            return @"Bad Gateway";
        case 503:
            return @"Service Unavailable";
        case 504:
            return @"Gateway Timeout";
        default:
            return [NSString stringWithFormat:@"Unknown Error (code %ld)", (long)code];
    }
}

@end
