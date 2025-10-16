//
//  BaseViewController.h
//  TelematicsApp
//
//  Created by DATA MOTION PTE. LTD. on 12.01.21.
//  Copyright © 2021 DATA MOTION PTE. LTD. All rights reserved.
//

@import UIKit;
#import "APIErrorHandler.h"
#import <RMessage/RMessage.h>
#import <SafariServices/SafariServices.h>
#import "TelematicsAppModel.h"

//BASE DEFAULT VIEWCONTROLLER HELPER

@interface BaseViewController: UIViewController <UIImagePickerControllerDelegate, UINavigationControllerDelegate, SFSafariViewControllerDelegate>

@property (nonatomic, strong, nullable) IBOutlet UIScrollView*      keyboardAvoidingScrollView;
@property (nonatomic, strong, nullable) APIErrorHandler*            errorHandler;
@property (assign, nonatomic) BOOL                                  needDisplayGPSAlert;
@property (readonly, nonatomic) BOOL                                hidesBackgroundImage;

+ (NSString* __nonnull)storyboardIdentifier;
- (void)showMessageWithTitle:(NSString* __nullable)title subTitle:(NSString* __nullable)subTitle type:(RMessageType)type;
- (void)setViewsHidden:(BOOL)hidden;
- (void)chatWithUser:(TelematicsAppModel* _Nonnull)appModel;

@end
