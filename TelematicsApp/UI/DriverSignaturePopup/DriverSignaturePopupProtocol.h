//
//  DriverSignaturePopupProtocol.h
//  TelematicsApp
//
//  Created by DATA MOTION PTE. LTD. on 11.10.20.
//  Copyright © 2021 DATA MOTION PTE. LTD. All rights reserved.
//

@import UIKit;
@import Foundation;
#import "DriverSignaturePopup.h"

@protocol DriverSignaturePopupProtocol <NSObject>

@required

- (void)submitSignatureButtonAction:(RPTrackProcessed *)track withNewTrackOriginCode:(NSString *)trackOriginCode;

@end
