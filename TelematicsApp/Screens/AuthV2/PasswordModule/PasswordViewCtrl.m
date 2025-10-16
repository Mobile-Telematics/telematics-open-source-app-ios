//
//  PasswordViewCtrl.m
//  TelematicsApp
//
//  Created by DATA MOTION PTE. LTD. on 14.06.21.
//  Copyright © 2021 DATA MOTION PTE. LTD. All rights reserved.
//

#import "PasswordViewCtrl.h"
#import "UIViewController+Preloader.h"
#import "UIImageView+WebCache.h"
#import "TelematicsAppRegPopup.h"
#import "InternalAPIRequest.h"
#import "SignInUserRequestData.h"
#import "SignInUserResponseObject.h"
#import "ResetPasswordViewCtrl.h"

@interface PasswordViewCtrl () <UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UITextField        *passField;
@property (weak, nonatomic) IBOutlet UIButton           *loginBtn;
@property (weak, nonatomic) IBOutlet UIButton           *backButton;
@property (weak, nonatomic) IBOutlet UILabel            *enterPassLbl;
@property (weak, nonatomic) IBOutlet UILabel            *errorLabel;
@property (weak, nonatomic) IBOutlet UIImageView        *mainLogoImg;
@property (weak, nonatomic) IBOutlet UILabel            *logoLbl;

@end

@implementation PasswordViewCtrl

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.passField makeFormFieldZero];
    [self.passField setBackgroundColor:[Color lightSeparatorColor]];
    [self.passField.layer setMasksToBounds:YES];
    [self.passField.layer setCornerRadius:20.0f];
    self.passField.secureTextEntry = YES;
    [self.passField.layer setBorderColor:[[Color grayColor] CGColor]];
    [self.passField.layer setBorderWidth:1.5];
    self.passField.secureTextEntry = YES;
    self.passField.placeholder = localizeString(@"enter password");
    
    [self.loginBtn setBackgroundColor:[Color officialMainAppColor]];
    [self.loginBtn.layer setMasksToBounds:YES];
    [self.loginBtn.layer setCornerRadius:25.0f];
    [self.loginBtn.titleLabel setFont:[Font medium13]];
    [self.loginBtn setTitle:self.signInBtnText forState:UIControlStateNormal];
    [self.loginBtn.titleLabel setFont:[Font medium14]];
    
    //Other Login
    UIFont *fontSpecial = [Font regular11];
    [self.backButton setTintColor:[UIColor lightGrayColor]];
    NSMutableAttributedString *backOtherEmail = [[NSMutableAttributedString alloc] initWithString:localizeString(@"Use different email")];
    [backOtherEmail addAttribute:NSFontAttributeName value:fontSpecial range:NSMakeRange(0, [backOtherEmail length])];
    [backOtherEmail addAttribute:NSUnderlineStyleAttributeName value:[NSNumber numberWithInteger:NSUnderlineStyleSingle] range:NSMakeRange(0, [backOtherEmail length])];
    [self.backButton setAttributedTitle:backOtherEmail forState:UIControlStateNormal];
    
    self.shiftHeight = -1;
    [self registerForKeyboardNotifications];
    if (self.needShowCreatePasswordMessage) {
        [self showErrorAlert:@"Welcome to the app, we detected you first\ntime login to the application. To make\nyour process seamless we sent you an\nemail with a link to create a password for\nyour account."];
    }
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [super touchesBegan:touches withEvent:event];
    [self.view endEditing:YES];
}

- (void)showErrorAlert:(NSString*)errorMessage {
    [[TelematicsAppRegPopup showMessage:localizeString(errorMessage) withTitle:localizeString(@"")]
     withConfirm:localizeString(@"OK") withArrow:YES
     onConfirm:^{
        
    } withCancel:localizeString(@"") onCancel:^{
        //DO NOTHING
    }];
}

#pragma mark Actions

- (IBAction)loginBtnClick:(id)sender {
    if (![self isValidPassword:self.passField.text]) {
        self.errorLabel.text = localizeString(@"validation_enter_symbols_six"); //6 SYMBOLS
        [self.errorLabel setHidden:NO];
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(DELAY_IMMEDIATELY_4_SEC * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self.errorLabel setHidden:YES];
        });
        return;
    }
    
    SignInUserRequestData *requestData = [[SignInUserRequestData alloc] init];
    requestData.Email = self.enteredEmail;
    requestData.Password = self.passField.text;
    
    [self dismissKeyboard];
    [self showPreloader];
    
    __weak typeof(self) weakSelf = self;
    [[InternalAPIRequest requestWithCompletion:^(id response, NSError *error) {
        [weakSelf hidePreloader];
        SignInUserResponseObject* resp = response;
        if (resp.error) {
            [GeneralService alert:localizeString(resp.error) title:localizeString(@"Error")];
            return;
        }
        if (error) {
            [GeneralService alert:localizeString(@"CommonError") title:localizeString(@"Error")];
            return;
        }
        NSLog(@"%@", resp);
        
        [GeneralService sharedService].device_token_number = resp.system.telematicsUserId;
        [GeneralService sharedService].jwt_token_number = resp.system.accessToken;
        [GeneralService sharedService].refresh_token_number = resp.system.refreshToken;
        [GeneralService sharedService].firebase_user_id = resp.system.firebaseId;
        [GeneralService sharedService].stored_userEmail = resp.personal.email;
        [GeneralService sharedService].stored_userPhone = resp.personal.phoneNumber;
        [GeneralService sharedService].stored_firstName = resp.personal.firstName;
        [GeneralService sharedService].stored_lastName = resp.personal.lastName;
        [GeneralService sharedService].stored_birthday = resp.personal.birthday;
        [GeneralService sharedService].stored_clientId = resp.personal.clientId;
        [GeneralService sharedService].stored_profilePictureLink = resp.personal.profileImage;
        
        if (resp.system.simpleMode != nil) {
            [GeneralService sharedService].simpleMode = [resp.system.simpleMode boolValue];
        } else {
            [GeneralService sharedService].simpleMode = NO;
        }
        
        //LOGIN EXIST USER IN APP
        [[GeneralService sharedService] loadProfileLocally:^{
            [[GeneralService sharedService] enterUserInApp];
        }];
    }] signInUser: requestData];
}

- (IBAction)getNewVerifyCodeOnEmail:(id)sender {
    ResetPasswordViewCtrl* resetPsswordViewCtrl = [self.storyboard instantiateViewControllerWithIdentifier:@"ResetPasswordViewCtrl"];
    [self.navigationController pushViewController:resetPsswordViewCtrl animated:YES];
}

- (IBAction)backBtnClick:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark Password Validation Helper

- (BOOL)isValidPassword:(NSString *)passwordString {
    NSString *stricterFilterString = @"^.{6,}$";
    NSPredicate *passwordTest = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", stricterFilterString];
    return [passwordTest evaluateWithObject:passwordString];
}

#pragma mark UITextFieldDelegate

- (void)textFieldDidBeginEditing:(UITextField *)textField {
    [self.errorHandler dismissActiveNotifNow];
    CGAffineTransform translate = CGAffineTransformMakeTranslation(0, -100.f);
    CGAffineTransform transform =  CGAffineTransformInvert(translate);

//    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(DELAY_IMMEDIATELY_04_SEC * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//        [UIView beginAnimations:@"LogoMoveAnimation" context:nil];
//        [UIView setAnimationCurve:UIViewAnimationCurveEaseInOut];
//        [UIView setAnimationDuration:0.4];
//
//        [UIView animateWithDuration:DELAY_IMMEDIATELY_04_SEC delay:0 options:UIViewAnimationOptionCurveEaseOut  animations:^{
//            [self.view setFrame:CGRectMake(0.f, -160.0f, self.view.bounds.size.width, self.view.bounds.size.height)];
//            self.mainLogoImg.transform = transform;
//            self.logoLbl.transform = transform;
//            [UIView commitAnimations];
//        } completion:^(BOOL finished) {
//            if (finished) {
//                //
//            }
//        }];
//    });
}

- (void)textFieldDidEndEditing:(UITextField *)codeField {
//    [UIView animateWithDuration:DELAY_IMMEDIATELY_03_SEC delay:0 options:UIViewAnimationOptionCurveEaseOut animations:^{
//        [self.view setFrame:CGRectMake(0.f, 0.0f, self.view.bounds.size.width, self.view.bounds.size.height)];
//        self.mainLogoImg.transform = CGAffineTransformMakeScale(1.0, 1.0);
//        self.logoLbl.transform = CGAffineTransformMakeScale(1.0, 1.0);
//        [UIView beginAnimations:@"zrLabelBackAnimation" context:nil];
//        [UIView setAnimationCurve:UIViewAnimationCurveEaseInOut];
//        [UIView setAnimationDuration:0.3];
//        [UIView commitAnimations];
//        
//    } completion:^(BOOL finished) {
//        [self dismissKeyboard];
//    }];
    [self dismissKeyboard];
}

- (void)dismissKeyboard {
    [self.passField resignFirstResponder];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    if (textField == self.passField) {
        [self.view endEditing:YES];
        [self loginBtnClick:self.loginBtn];
        return NO;
    } else {
        [self.view endEditing:YES];
        [self loginBtnClick:self.loginBtn];
    }
    return YES;
}

@end
