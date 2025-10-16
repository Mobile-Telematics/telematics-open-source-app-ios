//
//  SignUpEmailViewCtrl.m
//  TelematicsApp
//
//  Created by user on 18.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "SignUpEmailViewCtrl.h"
#import "CoreTabBarController.h"
#import "LoginViewCtrl.h"
#import "UIViewController+Preloader.h"
#import "CheckUserRequestData.h"
#import "CheckResponse.h"
#import "RegResponse.h"
#import "UIAlertView+Blocks.h"
#import "TelematicsAppRegPopup.h"
#import "NSDate+UI.h"
#import "NSDate+ISO8601.h"
#import "InternalAPIRequest.h"
#import "CreateUserRequestData.h"
#import "CreateUserResponseObject.h"

@interface SignUpEmailViewCtrl () <UITextFieldDelegate, SFSafariViewControllerDelegate>

@property (weak, nonatomic) IBOutlet UILabel            *welcomeLbl;

@property (weak, nonatomic) IBOutlet UITextField        *emailField;
@property (weak, nonatomic) IBOutlet UITextField        *passwordField;

@property (weak, nonatomic) IBOutlet UIButton           *joinBtn;

@property (weak, nonatomic) IBOutlet UIButton           *justUsingBtn;
@property (weak, nonatomic) IBOutlet UIButton           *privacyBtn;
@property (weak, nonatomic) IBOutlet UIButton           *termsBtn;

@property (nonatomic, strong) CheckResponse             *checkData;
@property (nonatomic, strong) RegResponse               *userData;
@property (weak, nonatomic) IBOutlet UILabel            *errorLabel;
@property (weak, nonatomic) IBOutlet UIImageView        *mainLogoImg;
@property (weak, nonatomic) IBOutlet UILabel            *logoLbl;

@end

@implementation SignUpEmailViewCtrl

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.emailField makeFormFieldZero];
    [self.emailField setBackgroundColor:[Color lightSeparatorColor]];
    [self.emailField.layer setMasksToBounds:YES];
    [self.emailField.layer setCornerRadius:20.0f];
    [self.emailField.layer setBorderColor:[[Color grayColor] CGColor]];
    [self.emailField.layer setBorderWidth:0.5];
    
    [self.passwordField makeFormFieldZero];
    [self.passwordField setBackgroundColor:[Color lightSeparatorColor]];
    [self.passwordField.layer setMasksToBounds:YES];
    [self.passwordField.layer setCornerRadius:20.0f];
    [self.passwordField.layer setBorderColor:[[Color grayColor] CGColor]];
    [self.passwordField.layer setBorderWidth:0.5];
    
    self.isSignUpButtonPressed = NO;
    
    [self.joinBtn setTintColor:[Color officialWhiteColor]];
    [self.joinBtn setTitleColor:[Color officialWhiteColor] forState:UIControlStateNormal];
    [self.joinBtn setBackgroundColor:[Color officialMainAppColor]];
    [self.joinBtn.layer setMasksToBounds:YES];
    [self.joinBtn.layer setCornerRadius:25.0f];
    [self.joinBtn.titleLabel setFont:[Font medium14]];

    [self.justUsingBtn setTintColor:[Color darkGrayColor83]];
    [self.justUsingBtn setTitleColor:[Color darkGrayColor83] forState:UIControlStateNormal];
    [self.justUsingBtn setBackgroundColor:[Color officialWhiteColor]];
    [self.justUsingBtn.layer setMasksToBounds:YES];
    [self.justUsingBtn.layer setCornerRadius:20.0f];
    [self.justUsingBtn.layer setBorderColor:[[Color officialWhiteColor] CGColor]];
    [self.justUsingBtn.layer setBorderWidth:0.4];
    NSMutableAttributedString *signUpTextMainPart = [[NSMutableAttributedString alloc] initWithString:@"Already have an account? "];
    NSMutableAttributedString *signUpTextLastPart = [[NSMutableAttributedString alloc] initWithString:@"Login"];
    [signUpTextMainPart addAttribute:NSFontAttributeName value:[Font bold15] range:NSMakeRange(0, [signUpTextMainPart length])];
    [signUpTextMainPart addAttribute:NSUnderlineStyleAttributeName value:[NSNumber numberWithInteger:NSUnderlineStyleNone] range:NSMakeRange(0, [signUpTextMainPart length])];
    [signUpTextMainPart addAttribute:NSForegroundColorAttributeName value:[Color darkGrayColor83] range:NSMakeRange(0, [signUpTextLastPart length])];
    [signUpTextLastPart addAttribute:NSFontAttributeName value:[Font bold15] range:NSMakeRange(0, [signUpTextLastPart length])];
    [signUpTextLastPart addAttribute:NSUnderlineStyleAttributeName value:[NSNumber numberWithInteger:NSUnderlineStyleSingle] range:NSMakeRange(0, [signUpTextLastPart length])];
    [signUpTextLastPart addAttribute:NSForegroundColorAttributeName value:[Color darkGrayColor83] range:NSMakeRange(0, [signUpTextLastPart length])];
    [signUpTextMainPart appendAttributedString:signUpTextLastPart];
    [self.justUsingBtn setAttributedTitle:signUpTextMainPart forState:UIControlStateNormal];
    
    [self.privacyBtn setTintColor:[UIColor lightGrayColor]];
    NSMutableAttributedString *privacyText = [[NSMutableAttributedString alloc] initWithString:localizeString(@"menuitem_privacy")];
    [privacyText addAttribute:NSFontAttributeName value:[Font light9] range:NSMakeRange(0, [privacyText length])];
    [privacyText addAttribute:NSUnderlineStyleAttributeName value:[NSNumber numberWithInteger:NSUnderlineStyleSingle] range:NSMakeRange(0, [privacyText length])];
    [self.privacyBtn setAttributedTitle:privacyText forState:UIControlStateNormal];
    
    [self.termsBtn setTintColor:[UIColor lightGrayColor]];
    NSMutableAttributedString *termsText = [[NSMutableAttributedString alloc] initWithString:localizeString(@"menuitem_terms")];
    [termsText addAttribute:NSFontAttributeName value:[Font light9] range:NSMakeRange(0, [termsText length])];
    [termsText addAttribute:NSUnderlineStyleAttributeName value:[NSNumber numberWithInteger:NSUnderlineStyleSingle] range:NSMakeRange(0, [termsText length])];
    [self.termsBtn setAttributedTitle:termsText forState:UIControlStateNormal];
    
    self.shiftHeight = -1;
    [self registerForKeyboardNotifications];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.emailField.text = nil;
    self.passwordField.text = nil;
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [super touchesBegan:touches withEvent:event];
    [self.view endEditing:YES];
}


#pragma mark Login Actions

- (IBAction)joinBtnClick:(id)sender {
    CheckUserRequestData* checkData = [[CheckUserRequestData alloc] init];
    checkData.Email = self.emailField.text;
    
    //CHECK USER EMAIL
    NSArray<NSString *> *errors = [checkData validateCheckEmail];
    if (errors) {
        self.errorLabel.text = localizeString(@"validation_invalid_email"); //BAD EMAIL
        [self.errorLabel setHidden:NO];
        
        //UPDATE ERROR LABEL AFTER 4 SECONDS
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(DELAY_IMMEDIATELY_4_SEC * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self.errorLabel setHidden:YES];
        });
        return;
    }
    
    if (![self isValidPassword:self.passwordField.text]) {
        self.errorLabel.text = localizeString(@"validation_enter_symbols_six"); //6 SYMBOLS
        [self.errorLabel setHidden:NO];
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(DELAY_IMMEDIATELY_4_SEC * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self.errorLabel setHidden:YES];
        });
        return;
    }
    
    CreateUserRequestData *requestData = [[CreateUserRequestData alloc] init];
    CreateUserProfileRequestObject *profileRequestData = [[CreateUserProfileRequestObject alloc] init];
    profileRequestData.Email = self.emailField.text;
    profileRequestData.Password = self.passwordField.text;
    requestData.User_Profile = profileRequestData;
    
    [self.view endEditing:YES];
    [self showPreloader];
    
    __weak typeof(self) weakSelf = self;
    [[InternalAPIRequest requestWithCompletion:^(id response, NSError *error) {
        [weakSelf hidePreloader];
        CreateUserResponseObject* resp = response;
        if (resp.error) {
            [weakSelf showErrorAlert:localizeString(resp.error)];
            return;
        }
        if (error) {
            [GeneralService alert:localizeString(@"Temporarily unavailable. Try again in a few minutes") title:@"Error"];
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
        [[GeneralService sharedService] enterUserInApp];
    }] createUser: requestData];
}

- (IBAction)loginWithPhone:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)privacyClick:(id)sender {
    NSURL *URL = [NSURL URLWithString:[NSString stringWithFormat:@"%@", [MainConfigurator sharedInstance].linkPrivacyPolicy]];
    SFSafariViewController *svc = [[SFSafariViewController alloc] initWithURL:URL];
    svc.delegate = self;
    svc.preferredControlTintColor = [Color officialMainAppColor];
    [self presentViewController:svc animated:YES completion:nil];
}

- (IBAction)termsClick:(id)sender {
    NSURL *URL = [NSURL URLWithString:[NSString stringWithFormat:@"%@", [MainConfigurator sharedInstance].linkTermsOfUse]];
    SFSafariViewController *svc = [[SFSafariViewController alloc] initWithURL:URL];
    svc.delegate = self;
    svc.preferredControlTintColor = [Color officialMainAppColor];
    [self presentViewController:svc animated:YES completion:nil];
}

- (void)safariViewControllerDidFinish:(SFSafariViewController *)controller {
    [self dismissViewControllerAnimated:true completion:nil];
}

- (void)showErrorAlert:(NSString*)errorMessage {
    [[TelematicsAppRegPopup showMessage:localizeString(errorMessage) withTitle:localizeString(@"")]
     withConfirm:localizeString(@"OK") withArrow:YES
     onConfirm:^{
        
    } withCancel:localizeString(@"") onCancel:^{
        //DO NOTHING
    }];
}

#pragma mark Password Validation Helper

- (BOOL)isValidPassword:(NSString *)passwordString {
    NSString *stricterFilterString = @"^.{6,}$";
    NSPredicate *passwordTest = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", stricterFilterString];
    return [passwordTest evaluateWithObject:passwordString];
}

#pragma mark UITextFieldDelegate

- (void)dismissKeyboard {
    [self.emailField resignFirstResponder];
    [self.passwordField resignFirstResponder];
}

- (void)textFieldDidBeginEditing:(UITextField *)textField {
//    CGAffineTransform translate = CGAffineTransformMakeTranslation(0, -100.f);
//    CGAffineTransform transform =  CGAffineTransformInvert(translate);
//    
//    [UIView beginAnimations:@"LogoMoveAnimation" context:nil];
//    [UIView setAnimationCurve:UIViewAnimationCurveEaseInOut];
//    [UIView setAnimationDuration:0.5];
//    
//    [UIView animateWithDuration:DELAY_IMMEDIATELY_05_SEC delay:0 options:UIViewAnimationOptionCurveEaseOut  animations:^{
//        [self.view setFrame:CGRectMake(0.f, -170.0f, self.view.bounds.size.width, self.view.bounds.size.height)];
//        self.mainLogoImg.transform = transform;
//        self.logoLbl.transform = transform;
//        [UIView commitAnimations];
//    } completion:^(BOOL finished) {
//        if (finished) {
//            //TO DO
//        }
//    }];
}

- (void)textFieldDidEndEditing:(UITextField *)codeField {
//    [UIView animateWithDuration:DELAY_IMMEDIATELY_03_SEC delay:0 options:UIViewAnimationOptionCurveEaseOut  animations:^{
//        [self.view setFrame:CGRectMake(0.f, 0.0f, self.view.bounds.size.width, self.view.bounds.size.height)];
//        self.mainLogoImg.transform = CGAffineTransformMakeScale(1.0, 1.0);
//        self.logoLbl.transform = CGAffineTransformMakeScale(1.0, 1.0);
//    } completion:^(BOOL finished) {
//    }];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    if (textField == self.emailField) {
        [self.passwordField becomeFirstResponder];
        return YES;
    } else if (textField == self.passwordField) {
        [self joinBtnClick:self.joinBtn];
        return YES;
    }
    return YES;
}

@end
