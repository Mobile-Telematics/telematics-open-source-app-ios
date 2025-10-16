//
//  LoginViewCtrl.m
//  TelematicsApp
//
//  Created by DATA MOTION PTE. LTD. on 14.06.21.
//  Copyright © 2021 DATA MOTION PTE. LTD. All rights reserved.
//

#import "LoginViewCtrl.h"
#import "CoreTabBarController.h"
#import "PasswordViewCtrl.h"
#import "UIViewController+Preloader.h"
#import "CheckUserRequestData.h"
#import "CheckResponse.h"
#import "RegResponse.h"
#import "UIAlertView+Blocks.h"
#import "TelematicsAppRegPopup.h"
#import "NSDate+UI.h"
#import "NSDate+ISO8601.h"
#import "SignUpEmailViewCtrl.h"
#import "InternalAPIRequest.h"
#import "CheckAndSetPasswordRequestData.h"
#import "CheckAndSetPasswordResponseData.h"

@interface LoginViewCtrl () <UITextFieldDelegate, SFSafariViewControllerDelegate>

@property (weak, nonatomic) IBOutlet UILabel            *welcomeLbl;

@property (weak, nonatomic) IBOutlet UITextField        *emailField;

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

@implementation LoginViewCtrl

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.emailField makeFormFieldZero];
    [self.emailField setBackgroundColor:[Color lightSeparatorColor]];
    [self.emailField.layer setMasksToBounds:YES];
    [self.emailField.layer setCornerRadius:20.0f];
    [self.emailField.layer setBorderColor:[[Color grayColor] CGColor]];
    [self.emailField.layer setBorderWidth:0.5];
    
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
    NSMutableAttributedString *signUpTextMainPart = [[NSMutableAttributedString alloc] initWithString:@"Don’t have an account? "];
    NSMutableAttributedString *signUpTextLastPart = [[NSMutableAttributedString alloc] initWithString:@"Sign Up"];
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
    
    [self.view endEditing:YES];
    
    CheckAndSetPasswordRequestData *requestData = [[CheckAndSetPasswordRequestData alloc] init];
    requestData.user_email = self.emailField.text;
    
    [self dismissKeyboard];
    [self showPreloader];
    
    [[InternalAPIRequest requestWithCompletion:^(id response, NSError *error) {
        CheckAndSetPasswordResponseData* resp = response;
        if (error) {
            [self hidePreloader];
            [GeneralService alert:localizeString(error.localizedDescription) title:@"Error"];
            return;
        }
        [self hidePreloader];
        if (resp.code == 0) {
            [self needPushToPasswordViewController:YES];
        } else if (resp.code == 1) {
            [self needPushToPasswordViewController:NO];
        } else if (resp.code == 2) {
            [self showAlertForNewUser];
        }
    }] checkUserExist: requestData];
}

- (void)showAlertForNewUser {
    [[TelematicsAppRegPopup showMessage:localizeString(@"You are not registered in the app,\nSign up and enjoy the app.") withTitle:localizeString(@"")]
     withConfirm:localizeString(@"Sign Up") withArrow:YES
     onConfirm:^{
        SignUpEmailViewCtrl* signUp = [self.storyboard instantiateViewControllerWithIdentifier:@"SignUpEmailViewCtrl"];
        [self.navigationController pushViewController:signUp animated:YES];
        
    } withCancel:localizeString(@"CANCEL") onCancel:^{
        //DO NOTHING
    }];
}

- (void) needPushToPasswordViewController:(BOOL)needShowCreatePasswordMessage {
    PasswordViewCtrl* passwordViewController = [self.storyboard instantiateViewControllerWithIdentifier:@"PasswordViewCtrl"];
    passwordViewController.enteredEmail = self.emailField.text;
    passwordViewController.needShowCreatePasswordMessage = needShowCreatePasswordMessage;
    [self.navigationController pushViewController:passwordViewController animated:YES];
}

- (IBAction)loginWithPhone:(id)sender {
    SignUpEmailViewCtrl* signUp = [self.storyboard instantiateViewControllerWithIdentifier:@"SignUpEmailViewCtrl"];
    [self.navigationController pushViewController:signUp animated:YES];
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


#pragma mark Password Validation Helper

- (BOOL)isValidPassword:(NSString *)passwordString {
    NSString *stricterFilterString = @"^.{6,}$";
    NSPredicate *passwordTest = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", stricterFilterString];
    return [passwordTest evaluateWithObject:passwordString];
}


#pragma mark JustLabel View

- (NSMutableAttributedString*)createJoinLabelImgCentered:(NSString*)joinText phoneText:(NSString*)phoneText {
    NSTextAttachment *imageAttachment = [[NSTextAttachment alloc] init];
    imageAttachment.image = [UIImage imageNamed:@"smartphone"];
    imageAttachment.bounds = CGRectMake(0, -3, imageAttachment.image.size.width, imageAttachment.image.size.height);
    NSAttributedString *attachmentString = [NSAttributedString attributedStringWithAttachment:imageAttachment];
    NSMutableAttributedString *completeText = [[NSMutableAttributedString alloc] initWithString:joinText];
    [completeText addAttribute:NSFontAttributeName value:[Font light12] range:NSMakeRange(0, [completeText length])];
    [completeText appendAttributedString:attachmentString];
    NSString *phoneUsageText = [NSString stringWithFormat:@" %@", phoneText];
    NSMutableAttributedString *textAfterIcon = [[NSMutableAttributedString alloc] initWithString:phoneUsageText];
    [textAfterIcon addAttribute:NSFontAttributeName value:[Font medium13] range:NSMakeRange(0, [phoneUsageText length])];
    [textAfterIcon addAttribute:NSForegroundColorAttributeName value:[Color officialGreenColor] range:NSMakeRange(0, [phoneUsageText length])];
    [completeText appendAttributedString:textAfterIcon];
    return completeText;
}


#pragma mark UITextFieldDelegate

- (void)dismissKeyboard {
    [self.emailField resignFirstResponder];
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
        [self joinBtnClick:self.joinBtn];
    }
    return YES;
}

@end
