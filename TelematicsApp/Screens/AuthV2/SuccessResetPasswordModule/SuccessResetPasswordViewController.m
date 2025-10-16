//
//  SuccessResetPasswordViewController.m
//  TelematicsApp
//
//  Created by user on 22.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "SuccessResetPasswordViewController.h"
#import "CoreTabBarController.h"
#import "UIViewController+Preloader.h"
#import "CheckUserRequestData.h"
#import "CheckResponse.h"
#import "RegResponse.h"
#import "UIAlertView+Blocks.h"
#import "TelematicsAppRegPopup.h"
#import "NSDate+UI.h"
#import "NSDate+ISO8601.h"
#import "InternalAPIRequest.h"
#import "ResetPasswordRequestData.h"
#import "ResetPasswordResponseObject.h"
#import "SuccessResetPasswordViewController.h"

@interface SuccessResetPasswordViewController ()

@property (weak, nonatomic) IBOutlet UIButton           *joinBtn;

@property (nonatomic, strong) CheckResponse             *checkData;
@property (nonatomic, strong) RegResponse               *userData;

@end

@implementation SuccessResetPasswordViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.joinBtn setTintColor:[Color officialWhiteColor]];
    [self.joinBtn setTitleColor:[Color officialWhiteColor] forState:UIControlStateNormal];
    [self.joinBtn setBackgroundColor:[Color officialMainAppColor]];
    [self.joinBtn.layer setMasksToBounds:YES];
    [self.joinBtn.layer setCornerRadius:25.0f];
    [self.joinBtn.titleLabel setFont:[Font medium14]];
    
    self.shiftHeight = -1;
    [self registerForKeyboardNotifications];
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [super touchesBegan:touches withEvent:event];
    [self.view endEditing:YES];
}

#pragma mark Login Actions

- (IBAction)joinBtnClick:(id)sender {
    [self.view endEditing:YES];
    [self.navigationController popToRootViewControllerAnimated:YES];
}

- (IBAction)resendButtonClick:(id)sender {
    ResetPasswordRequestData *requestData = [[ResetPasswordRequestData alloc] init];
    requestData.user_email = self.enteredEmail;
    [self showPreloader];
    
    [[InternalAPIRequest requestWithCompletion:^(id response, NSError *error) {
        [self hidePreloader];
    }] resetPassword: requestData];
}

- (void)safariViewControllerDidFinish:(SFSafariViewController *)controller {
    [self dismissViewControllerAnimated:true completion:nil];
}

@end
