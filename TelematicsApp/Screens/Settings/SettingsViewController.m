//
//  SettingsViewController.m
//  TelematicsApp
//
//  Created by DATA MOTION PTE. LTD. on 20.09.21.
//  Copyright © 2021 DATA MOTION PTE. LTD. All rights reserved.
//

#import "SettingsViewController.h"
#import "SettingsMenuCell.h"
#import "SettingsNoIconCell.h"
#import "SettingsBatteryCell.h"
#import "SettingsAccidentCell.h"
#import "ProfileViewController.h"
#import "DriveModeViewCtrl.h"
#import "LeaderboardViewCtrl.h"
#import "MeasuresViewCtrl.h"
#import "ChangeCompanyIdViewCtrl.h"
#import <MessageUI/MessageUI.h>
#import "InternalAPIRequest.h"
#import "DeleteAccountRequestData.h"
#import "DeleteAccountResponseObject.h"

@interface SettingsViewController () <UITableViewDelegate, UITableViewDataSource, MFMailComposeViewControllerDelegate>

@property (strong, nonatomic) TelematicsAppModel                *appModel;

@property (weak, nonatomic) IBOutlet UITableView                *tableView;
@property (weak, nonatomic) IBOutlet UILabel                    *mainTitle;
@property (weak, nonatomic) IBOutlet UILabel                    *appVersionLabel;
@property (weak, nonatomic) IBOutlet UILabel                    *sdkVersionLabel;

@end

@implementation SettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    //INITIALIZE USER APP MODEL
    self.appModel = [TelematicsAppModel MR_findFirstByAttribute:@"current_user" withValue:@1];
    self.mainTitle.text = localizeString(@"settings_title");
    
    NSDictionary *infoDictionary = [[NSBundle mainBundle]infoDictionary];
    NSString *appVersion = infoDictionary[@"CFBundleShortVersionString"];
    NSString *telematicsSDKVersion = [[RPEntry instance] getSdkVersion];
    self.appVersionLabel.text = [NSString stringWithFormat:localizeString(@"app_version"), appVersion];
    self.sdkVersionLabel.text = [NSString stringWithFormat:localizeString(@"telematics_sdk_version"), telematicsSDKVersion];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(reloadSettings) name:@"reloadOnDemandSettingsPage" object:nil];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
}


#pragma mark - UITableViewDataSource Methods

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 6;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if (section == 0) {
        return 4;
    } else if (section == 1) {
        return 2;
    } else if (section == 2) {
        return 4;
    } else if (section == 3) {
        return 1;
    } else if (section == 4) {
        return 2;
    } else if (section == 5) {
        return 1;
    } else {
        return 0;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.section == 0) {
        SettingsMenuCell *cell = [tableView dequeueReusableCellWithIdentifier:@"SettingsMenuCell"];
        if (!cell) {
            cell = [[SettingsMenuCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"SettingsMenuCell"];
        }
        
        cell.uberLogo.hidden = YES;
        
        if (indexPath.row == 0) {
            cell.titleLbl.text = localizeString(@"menuitem_tsettings");
            [cell.iconImg setImage:[UIImage imageNamed:@"ic_telematics"]];
        } else if (indexPath.row == 1) {
            cell.titleLbl.text = localizeString(@"menuitem_measures");
            [cell.iconImg setImage:[UIImage imageNamed:@"ic_meas"]];
        } else if (indexPath.row == 2) {
            cell.titleLbl.text = localizeString(@"menuitem_companyId");
            [cell.iconImg setImage:[UIImage imageNamed:@"ic_add_dealer"]];
        } else if (indexPath.row == 3) {
            cell.titleLbl.text = localizeString(@"menuitem_logbook");
            [cell.iconImg setImage:[UIImage imageNamed:@"ic_loglook"]];
        }
        return cell;
        
    } else if (indexPath.section == 1 || indexPath.section == 3) {
        
        SettingsNoIconCell *cell = [tableView dequeueReusableCellWithIdentifier:@"SettingsNoIconCell"];
        if (!cell) {
            cell = [[SettingsNoIconCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"SettingsNoIconCell"];
        }
        
        if (indexPath.row == 0) {
            cell.titleLbl.text = @"";
            cell.titleLbl.textColor = [Color officialRedColor];
            cell.arrow.hidden = YES;
            cell.userInteractionEnabled = NO;
        } else if (indexPath.row == 1) {
            cell.titleLbl.text = localizeString(@"menuitem_logout");
            cell.titleLbl.textColor = [Color officialRedColor];
            cell.arrow.hidden = YES;
        }
        return cell;
        
    } else if (indexPath.section == 2) {
        
        SettingsNoIconCell *cell = [tableView dequeueReusableCellWithIdentifier:@"SettingsNoIconCell"];
        if (!cell) {
            cell = [[SettingsNoIconCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"SettingsNoIconCell"];
        }
        
        if (indexPath.row == 0) {
            cell.titleLbl.text = localizeString(@"menuitem_privacy");
        } else if (indexPath.row == 1) {
            cell.titleLbl.text = localizeString(@"menuitem_terms");
        } else if (indexPath.row == 2) {
            cell.titleLbl.text = localizeString(@"menuitem_rate");
        } else if (indexPath.row == 3) {
            cell.titleLbl.text = localizeString(@"menuitem_help");
        }
        return cell;
        
    } else if (indexPath.section == 4) {
        
        if (indexPath.row == 0) {
            
            SettingsBatteryCell *cell = [tableView dequeueReusableCellWithIdentifier:@"SettingsBatteryCell"];
            if (!cell) {
                cell = [[SettingsBatteryCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"SettingsBatteryCell"];
            }
            cell.titleLbl.text = localizeString(@"Battery Saver");
            
            if ([[RPEntry instance] isAggressiveHeartbeats]) {
                [cell.bleSwitch setOn:NO];
            } else {
                [cell.bleSwitch setOn:YES];
            }
            
            return cell;
            
        } else {
            SettingsAccidentCell *cell = [tableView dequeueReusableCellWithIdentifier:@"SettingsAccidentCell"];
            if (!cell) {
                cell = [[SettingsAccidentCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"SettingsAccidentCell"];
            }
            cell.titleLbl.text = localizeString(@"Accidents Detection");
            [cell.accidentSwitch addTarget:self action:@selector(presentAccidentAlert) forControlEvents:UIControlEventTouchUpInside];
            
            BOOL isAccidentsEnabled = [[RPEntry instance] isAccidentDetectionEnabled];
            if (isAccidentsEnabled) {
                [cell.accidentSwitch setOn:YES];
            } else {
                [cell.accidentSwitch setOn:NO];
            }
            
            return cell;
        }
    } else {
        SettingsNoIconCell *cell = [tableView dequeueReusableCellWithIdentifier:@"SettingsNoIconCell"];
        if (!cell) {
            cell = [[SettingsNoIconCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"SettingsNoIconCell"];
        }
        
        cell.titleLbl.text = localizeString(@"menuitem_delete_account");
        cell.titleLbl.textColor = [Color officialRedColor];
        cell.arrow.hidden = YES;
        return cell;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [self tableView:tableView cellForRowAtIndexPath:indexPath];
    CGFloat height = cell.frame.size.height;
    return height;
}


#pragma mark UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
	if (indexPath.section == 0) {
		if (indexPath.row == 0) {
            [self settingsTelematicsClick];
        } else if (indexPath.row == 1) {
            [self openMeasuresSettings];
        } else if (indexPath.row == 2) {
            [self openJoinCompany];
        } else if (indexPath.row == 3) {
            [self openDriverLogbook];
        }
	} else if (indexPath.section == 1) {
		if (indexPath.row == 1) {
			[self logoutButtonPressed];
		}
	} else if (indexPath.section == 2) {
        if (indexPath.row == 0) {
            [self settingsPrivacyClick];
        } else if (indexPath.row == 1) {
            [self settingsTermsClick];
        } else if (indexPath.row == 2) {
            [self settingsRateAppClick];
        } else if (indexPath.row == 3) {
            [self settingsHelpClick];
        }
	} else if (indexPath.section == 4) {
        if (indexPath.row == 0) {
//            [self selectTrackingModeClick];
        }
    } else if (indexPath.section == 5) {
        if (indexPath.row == 0) {
            [self deleteAccountClick];
        }
    }
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

- (void)openUserProfile {
    ProfileViewController *profileVC = [[UIStoryboard storyboardWithName:@"Profile" bundle:nil] instantiateInitialViewController];
    profileVC.hideBackButton = YES;
    [self.navigationController pushViewController:profileVC animated:YES];
}

//- (void)openConnectOBDDevice {
//    ConnectOBDViewCtrl *connectVC = [[UIStoryboard storyboardWithName:@"ConnectOBD" bundle:nil] instantiateInitialViewController];
//    UINavigationController *navController = [[UINavigationController alloc] initWithRootViewController:connectVC];
//    navController.modalPresentationStyle = UIModalPresentationOverFullScreen;
//    navController.navigationBar.hidden = YES;
//    [self presentViewController:navController animated:YES completion:nil];
//}

- (void)openMeasuresSettings {
    MeasuresViewCtrl *meas = [self.storyboard instantiateViewControllerWithIdentifier:@"MeasuresViewCtrl"];
    [self.navigationController pushViewController:meas animated:YES];
}

- (void)openJoinCompany {
    ChangeCompanyIdViewCtrl *cEdit = [self.storyboard instantiateViewControllerWithIdentifier:@"ChangeCompanyIdViewCtrl"];
    [self.navigationController pushViewController:cEdit animated:YES];
}

- (void)openDriverLogbook {
    UIStoryboard *storyboard = [UIStoryboard storyboardWithName:@"LogBook" bundle:nil];
    LogBookViewController *logbookVC = [storyboard instantiateViewControllerWithIdentifier:@"LogBookViewController"];
    UIBarButtonItem *backButton = [[UIBarButtonItem alloc]
                                   initWithTitle:@""
                                   style:UIBarButtonItemStylePlain
                                   target:nil
                                   action:nil];
    self.navigationItem.backBarButtonItem = backButton;
    [self.navigationController pushViewController:logbookVC animated:YES];
}

- (void)openChat {
    //TODO CHAT CONNECTION
}
    
- (void)settingsHowItWorksClick {
    NSURL *URL = [NSURL URLWithString:[NSString stringWithFormat:@"%@", [BaseConfigurator sharedInstance].linkHowItWorks]];
    SFSafariViewController *svc = [[SFSafariViewController alloc] initWithURL:URL];
    svc.delegate = self;
    svc.preferredControlTintColor = [Color officialMainAppColor];
    [self presentViewController:svc animated:YES completion:nil];
}

- (void)settingsTelematicsClick {
    NSURL *URL = [NSURL URLWithString:[NSString stringWithFormat:@"%@", [BaseConfigurator sharedInstance].telematicsSettingsOS13]];
    if IS_OS_12_OR_OLD
        URL = [NSURL URLWithString:[NSString stringWithFormat:@"%@", [BaseConfigurator sharedInstance].telematicsSettingsOS12]];
    SFSafariViewController *svc = [[SFSafariViewController alloc] initWithURL:URL];
    svc.delegate = self;
    svc.preferredControlTintColor = [Color officialGreenColor];
    [self presentViewController:svc animated:YES completion:nil];
}

- (void)settingsPrivacyClick {
    NSURL *URL = [NSURL URLWithString:[NSString stringWithFormat:@"%@", [MainConfigurator sharedInstance].linkPrivacyPolicy]];
    SFSafariViewController *svc = [[SFSafariViewController alloc] initWithURL:URL];
    svc.delegate = self;
    svc.preferredControlTintColor = [Color officialMainAppColor];
    [self presentViewController:svc animated:YES completion:nil];
}

- (void)settingsTermsClick {
    NSURL *URL = [NSURL URLWithString:[NSString stringWithFormat:@"%@", [MainConfigurator sharedInstance].linkTermsOfUse]];
    SFSafariViewController *svc = [[SFSafariViewController alloc] initWithURL:URL];
    svc.delegate = self;
    svc.preferredControlTintColor = [Color officialMainAppColor];
    [self presentViewController:svc animated:YES completion:nil];
}

- (void)settingsRateAppClick {
    NSString *link = [NSString stringWithFormat:@"itms-apps://itunes.apple.com/us/app/id%@?action=write-review", [MainConfigurator sharedInstance].appStoreAppId];
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:link] options:@{} completionHandler:nil];
}

- (void)selectTrackingModeClick {
    DriveModeViewCtrl *dmEdit = [self.storyboard instantiateViewControllerWithIdentifier:@"DriveModeViewCtrl"];
    CATransition *transition = [[CATransition alloc] init];
    transition.duration = 0.5;
    transition.type = kCATransitionPush;
    transition.subtype = kCATransitionFromRight;
    [transition setTimingFunction:[CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionDefault]];
    [self.view.window.layer addAnimation:transition forKey:kCATransition];
    
    dmEdit.modalPresentationStyle = UIModalPresentationCustom;
    dmEdit.modalTransitionStyle = UIModalTransitionStyleCoverVertical;
    [self presentViewController:dmEdit animated:NO completion:nil];
}
    
- (void)logoutButtonPressed {
    UIAlertController *alert = [UIAlertController
                                alertControllerWithTitle:localizeString(@"Logout")
                                message:localizeString(@"Are you sure you want to quit?")
                                preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction *noButton = [UIAlertAction
                               actionWithTitle:localizeString(@"Cancel")
                               style:UIAlertActionStyleDefault
                               handler:^(UIAlertAction *action) {
                               }];
    
    UIAlertAction *yesButton = [UIAlertAction
                                actionWithTitle:localizeString(@"Yes")
                                style:UIAlertActionStyleDestructive
                                handler:^(UIAlertAction *action) {
                                    [[GeneralService sharedService] logout];
                                }];
    
    [alert addAction:noButton];
    [alert addAction:yesButton];
    
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)deleteAccountClick {
    UIAlertController *alert = [UIAlertController
                                alertControllerWithTitle:localizeString(@"Attention")
                                message:localizeString(@"delete_account_question")
                                preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction *noButton = [UIAlertAction
                               actionWithTitle:localizeString(@"Cancel")
                               style:UIAlertActionStyleDefault
                               handler:^(UIAlertAction *action) {
                               }];
    
    __weak typeof(self) weakSelf = self;
    UIAlertAction *yesButton = [UIAlertAction
                                actionWithTitle:localizeString(@"Yes")
                                style:UIAlertActionStyleDestructive
                                handler:^(UIAlertAction *action) {
                                    [weakSelf deleteAccount];
                                }];
    
    [alert addAction:noButton];
    [alert addAction:yesButton];
    
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)deleteAccount {
    
    DeleteAccountRequestData *requestData = [[DeleteAccountRequestData alloc] init];
    requestData.firebaseId = [GeneralService sharedService].firebase_user_id;
    
    [self showPreloader];
    
    __weak typeof(self) weakSelf = self;
    [[InternalAPIRequest requestWithCompletion:^(id response, NSError *error) {
        [weakSelf hidePreloader];
        if (error) {
            [GeneralService alert:localizeString(@"Temporarily unavailable. Try again in a few minutes") title:@"Error"];
            return;
        }
        
        [[GeneralService sharedService] logout];
    }] deleteAccount:requestData];
    
}

- (void)settingsHelpClick {
    [self chatWithUser:self.appModel];
}

- (void)mailComposeController:(MFMailComposeViewController*)controller didFinishWithResult:(MFMailComposeResult)result error:(NSError*)error {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)safariViewControllerDidFinish:(SFSafariViewController *)controller {
    //[self dismissViewControllerAnimated:true completion:nil];
}


#pragma mark - Back Navigation

- (IBAction)dismissSettings:(id)sender {
    if (@available(iOS 13.0, *)) {
        [self dismissViewControllerAnimated:YES completion:nil];
    } else {
        CATransition *transition = [[CATransition alloc] init];
        transition.duration = 0.3;
        transition.type = kCATransitionPush;
        transition.subtype = kCATransitionFromLeft;
        [transition setTimingFunction:[CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionDefault]];
        [self.view.window.layer addAnimation:transition forKey:kCATransition];
        [self dismissViewControllerAnimated:NO completion:nil];
    }
}


#pragma mark - TableView Delegate

- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view forSection:(NSInteger)section {
    if ([view isKindOfClass:[UITableViewHeaderFooterView class]]) {
        UITableViewHeaderFooterView * headerView = (UITableViewHeaderFooterView *) view;
        headerView.backgroundColor  = [UIColor redColor];
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0.1f;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 0.1f;
}

- (UIStatusBarStyle)preferredStatusBarStyle {
    return UIStatusBarStyleLightContent;
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)reloadSettings {
    [self.tableView reloadData];
}


#pragma mark - Accidents On Power Alert

- (void)presentAccidentAlert {
    BOOL isAccidentsEnabled = [[RPEntry instance] isAccidentDetectionEnabled];
    if (isAccidentsEnabled) {
        [[RPEntry instance] setAccidentDetectionEnabled:NO];
        [self.tableView reloadData];
    } else {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:localizeString(@"Attention")
                                                                       message:localizeString(@"Enabling accidents detection can increase the battery drain.")
                                                                preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction *yesAction = [UIAlertAction actionWithTitle:localizeString(@"Cancel") style:UIAlertActionStyleDefault
                                                          handler:^(UIAlertAction *action) {
                                                            [[RPEntry instance] setAccidentDetectionEnabled:NO];
                                                            [self.tableView reloadData];
                                                          }];
        UIAlertAction *noAction = [UIAlertAction actionWithTitle:localizeString(@"Ok") style:UIAlertActionStyleCancel
                                                         handler:^(UIAlertAction *action) {
                                                            [[RPEntry instance] setAccidentDetectionEnabled:YES];
                                                            [self.tableView reloadData];
                                                         }];
        [alert addAction:yesAction];
        [alert addAction:noAction];
        [self presentViewController:alert animated:YES completion:nil];
    }
}
@end
