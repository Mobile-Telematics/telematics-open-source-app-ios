//
//  UploadPhotoRequestData.h
//  TelematicsApp
//
//  Created by user on 23.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "RequestData.h"

NS_ASSUME_NONNULL_BEGIN

@interface UploadPhotoRequestData : RequestData

@property (nonatomic, copy) NSString *uid;
@property (nonatomic, copy) NSData *imageData;

@end

NS_ASSUME_NONNULL_END
