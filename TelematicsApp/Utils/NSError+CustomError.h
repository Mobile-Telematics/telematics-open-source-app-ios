//
//  NSError+CustomError.h
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 19/09/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface NSError (CustomError)

+ (instancetype)errorWithCode:(NSInteger)code;

@end
