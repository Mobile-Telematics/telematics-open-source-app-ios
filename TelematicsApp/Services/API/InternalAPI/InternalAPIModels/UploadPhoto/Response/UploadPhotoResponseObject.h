//
//  UploadPhotoResponseObject.h
//  TelematicsApp
//
//  Created by user on 23.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface UploadPhotoResponseObject : ResponseObject

@property (nonatomic, strong) NSString<Optional>* imageUrl;
@property (nonatomic, strong) NSString<Optional>* message;

@end

NS_ASSUME_NONNULL_END
