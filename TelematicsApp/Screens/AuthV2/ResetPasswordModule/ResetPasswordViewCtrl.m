//
//  ResetPasswordViewCtrl.m
//  TelematicsApp
//
//  Created by user on 21.01.2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

#import "ResetPasswordViewCtrl.h"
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

@interface ResetPasswordViewCtrl () <UITextFieldDelegate, SFSafariViewControllerDelegate>

@property (weak, nonatomic) IBOutlet UITextField        *emailField;

@property (weak, nonatomic) IBOutlet UIButton           *joinBtn;

@property (nonatomic, strong) CheckResponse             *checkData;
@property (nonatomic, strong) RegResponse               *userData;
@property (weak, nonatomic) IBOutlet UILabel            *errorLabel;
@property (weak, nonatomic) IBOutlet UIImageView        *mainLogoImg;
@property (weak, nonatomic) IBOutlet UILabel            *logoLbl;

@end

@implementation ResetPasswordViewCtrl

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.emailField makeFormFieldZero];
    [self.emailField setBackgroundColor:UIColor.clearColor];
    [self.emailField.layer setMasksToBounds:YES];
    [self.emailField.layer setCornerRadius:20.0f];
    [self.emailField.layer setBorderColor:[[Color grayColor] CGColor]];
    [self.emailField.layer setBorderWidth:0.5];
    
    [self.joinBtn setTintColor:[Color officialWhiteColor]];
    [self.joinBtn setTitleColor:[Color officialWhiteColor] forState:UIControlStateNormal];
    [self.joinBtn setBackgroundColor:[Color officialMainAppColor]];
    [self.joinBtn.layer setMasksToBounds:YES];
    [self.joinBtn.layer setCornerRadius:25.0f];
    [self.joinBtn.titleLabel setFont:[Font medium14]];
    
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
    
    ResetPasswordRequestData *requestData = [[ResetPasswordRequestData alloc] init];
    requestData.user_email = self.emailField.text;
    
    [self dismissKeyboard];
    [self showPreloader];
    
    [[InternalAPIRequest requestWithCompletion:^(id response, NSError *error) {
        if (error) {
            [self hidePreloader];
            [GeneralService alert:localizeString(@"Temporarily unavailable. Try again in a few minutes") title:@"Error"];
            return;
        }
        [self hidePreloader];
        [self needPushToSuccessResetPasswordViewController];
    }] resetPassword: requestData];
}

- (void) needPushToSuccessResetPasswordViewController {
    SuccessResetPasswordViewController* successResetPsswordViewCtrl = [self.storyboard instantiateViewControllerWithIdentifier:@"SuccessResetPasswordViewController"];
    successResetPsswordViewCtrl.enteredEmail = self.emailField.text;
    [self.navigationController pushViewController:successResetPsswordViewCtrl animated:YES];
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
