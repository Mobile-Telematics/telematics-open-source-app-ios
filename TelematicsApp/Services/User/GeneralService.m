//
//  GeneralService.m
//  TelematicsApp
//
//  Created by DATA MOTION PTE. LTD. on 20.01.21.
//  Copyright © 2021 DATA MOTION PTE. LTD. All rights reserved.
//

#import "GeneralService.h"
#import "SceneDelegate.h"
#import "SDImageCache.h"
#import "SDWebImageManager.h"
#import "UIImageView+WebCache.h"
#import "ProfileResponse.h"
#import "RefreshTokenRequestData.h"
#import "VehicleResponse.h"
#import "InternalAPIRequest.h"
#import "GetProfileRequestData.h"
#import "GetProfileResponseObject.h"
@import Intercom;

@interface GeneralService ()

@property (strong, nonatomic) TelematicsAppModel                    *appModel;
@property (strong, nonatomic) TelematicsLeaderboardModel            *leaderboardUser;
@property (nonatomic, strong) VehicleResultResponse                 *vehicles;
@property (nonatomic, assign) BOOL                                  isLoggedOn;

@end

@implementation GeneralService

+ (instancetype)sharedService {
    static GeneralService *_sharedService = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _sharedService = [[GeneralService alloc] init];
        [_sharedService loadCredentials];
    });
    return _sharedService;
}

- (void)saveCredentials {
    
    //SAVE DATA IF NEEDED FOR YOU
    defaults_set_object(@"authBearerTokenKey", self.jwt_token_number);
    defaults_set_object(@"authBearerRefreshTokenKey", self.refresh_token_number);
    defaults_set_object(@"authVirtualDeviceTokenKey", self.device_token_number);
    defaults_set_object(@"authUserFirebaseId", self.firebase_user_id);
    
    defaults_set_object(@"authUserEmail", self.stored_userEmail);
    defaults_set_object(@"authUserPhone", self.stored_userPhone);
    defaults_set_object(@"authUserFirstName", self.stored_firstName);
    defaults_set_object(@"authUserLastName", self.stored_lastName);
    defaults_set_object(@"authUserBirthday", self.stored_birthday);
    defaults_set_object(@"authUserAddress", self.stored_address);
    defaults_set_object(@"autUserGender", self.stored_gender);
    defaults_set_object(@"autUserMaritalStatus", self.stored_maritalStatus);
    defaults_set_object(@"autUserChildrenCount", self.stored_childrenCount);
    defaults_set_object(@"autUserClientId", self.stored_clientId);
    defaults_set_object(@"authUserProfilePictureLink", self.stored_profilePictureLink);
    defaults_set_bool(@"authSimpleMode", self.simpleMode);
    
    if (self.device_token_number) {
        self.isLoggedOn = YES;
    }
}

- (void)loadCredentials {
    
    //LOAD USER CREDENTIALS NOW
    self.jwt_token_number = [[NSUserDefaults standardUserDefaults] valueForKey:@"authBearerTokenKey"];
    self.refresh_token_number = [[NSUserDefaults standardUserDefaults] valueForKey:@"authBearerRefreshTokenKey"];
    self.device_token_number = [[NSUserDefaults standardUserDefaults] valueForKey:@"authVirtualDeviceTokenKey"];
    self.firebase_user_id = [[NSUserDefaults standardUserDefaults] valueForKey:@"authUserFirebaseId"];
    
    self.stored_userEmail =  [[NSUserDefaults standardUserDefaults] valueForKey:@"authUserEmail"];
    self.stored_userPhone = [[NSUserDefaults standardUserDefaults] valueForKey:@"authUserPhone"];
    self.stored_firstName = [[NSUserDefaults standardUserDefaults] valueForKey:@"authUserFirstName"];
    self.stored_lastName = [[NSUserDefaults standardUserDefaults] valueForKey:@"authUserLastName"];
    self.stored_birthday = [[NSUserDefaults standardUserDefaults] valueForKey:@"authUserBirthday"];
    self.stored_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"authUserAddress"];
    self.stored_gender = [[NSUserDefaults standardUserDefaults] valueForKey:@"autUserGender"];
    self.stored_maritalStatus = [[NSUserDefaults standardUserDefaults] valueForKey:@"autUserMaritalStatus"];
    self.stored_childrenCount = [[NSUserDefaults standardUserDefaults] valueForKey:@"autUserChildrenCount"];
    self.stored_clientId = [[NSUserDefaults standardUserDefaults] valueForKey:@"autUserClientId"];
    self.stored_profilePictureLink = [[NSUserDefaults standardUserDefaults] valueForKey:@"authUserProfilePictureLink"];
    self.simpleMode = [[NSUserDefaults standardUserDefaults] boolForKey:@"authSimpleMode"];
    
    if (self.device_token_number) {
        self.isLoggedOn = YES;
    }
}

- (void)loadProfileLocally:(VoidBlock)completion {
    if (!self.isLoggedOn) {
        completion();
        return;
    }
    [self applyProfileInformationInCore:completion];
}

- (void)applyProfileInformationInCore:(VoidBlock)completion {
    
    self.appModel = [TelematicsAppModel MR_findFirstByAttribute:@"current_user" withValue:@1];
    
    if (self.appModel == nil) {
        self.appModel = [TelematicsAppModel MR_createEntity];
        self.appModel.current_user = @1;
        self.appModel = [TelematicsAppModel MR_findFirstByAttribute:@"current_user" withValue:@1];
    }
    
    self.leaderboardUser = [TelematicsLeaderboardModel MR_findFirstByAttribute:@"leaderboard_user" withValue:@1];
    
    if (self.leaderboardUser == nil) {
        self.leaderboardUser = [TelematicsLeaderboardModel MR_createEntity];
        self.leaderboardUser.leaderboard_user = @1;
        self.leaderboardUser = [TelematicsLeaderboardModel MR_findFirstByAttribute:@"leaderboard_user" withValue:@1];
    }
    
    self.appModel.userFirebaseId = [GeneralService sharedService].firebase_user_id;
    self.appModel.userEmail = [GeneralService sharedService].stored_userEmail;
    self.appModel.userPhone = [GeneralService sharedService].stored_userPhone;
    self.appModel.userProfilePictureLink = [GeneralService sharedService].stored_profilePictureLink;
    self.appModel.userFirstName = [GeneralService sharedService].stored_firstName;
    self.appModel.userLastName = [GeneralService sharedService].stored_lastName;
    self.appModel.userBirthday = [GeneralService sharedService].stored_birthday;
    self.appModel.userAddress = [GeneralService sharedService].stored_address;
    self.appModel.simpleMode = [GeneralService sharedService].simpleMode;
    self.appModel.userClientId = [GeneralService sharedService].stored_clientId;
    self.appModel.userProfilePictureLink = [GeneralService sharedService].stored_profilePictureLink;
    NSString *firstName = [GeneralService sharedService].stored_firstName != nil ? [GeneralService sharedService].stored_firstName : @"";
    NSString *lastName = [GeneralService sharedService].stored_lastName != nil ? [GeneralService sharedService].stored_lastName : @"";
    self.appModel.userFullName = [NSString stringWithFormat:@"%@ %@", firstName, lastName];
    
    if ([[GeneralService sharedService].stored_childrenCount isEqual:@""]) { //CHECK IF IT'S STRING IN DATABASE
        self.appModel.userChildrenCount = @0;
    } else {
        self.appModel.userChildrenCount = [GeneralService sharedService].stored_childrenCount;
    }
    
    if (self.isLoggedOn) {
        [self saveCredentials];
    }
    [self registerUserIntoIntercom];
    dispatch_async(dispatch_get_global_queue(0,0), ^{
        NSData * data = [[NSData alloc] initWithContentsOfURL:[NSURL URLWithString:self.appModel.userProfilePictureLink]];
        if (data != nil) {
            self.appModel.userPhotoData = data;
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [CoreDataCoordinator saveCoreDataCoordinatorContext];
            [[NSNotificationCenter defaultCenter] postNotificationName:@"updateUserInfo" object:self];
            completion();
        });
    });
}

- (void)loadProfileFromServer:(CompletionBlock)completion {
    if ([GeneralService sharedService].firebase_user_id) {
        GetProfileRequestData *requestData = [[GetProfileRequestData alloc] init];
        requestData.firebaseId = [GeneralService sharedService].firebase_user_id;
        [[InternalAPIRequest requestWithCompletion:^(id response, NSError *error) {
            if (error) {
                completion(false, error);
                return;
            }
            GetProfileResponseObject* resp = response;
            
            [GeneralService sharedService].device_token_number = resp.system.telematicsUserId;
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
            
            __weak typeof(self) weakSelf = self;
            [self loadProfileLocally:^{
                [weakSelf loadUserVehicles:completion];
            }];
        }] getProfile: requestData];
    } else {
        [[InternalAPIRequest requestWithCompletion:^(id response, NSError *error) {
            if (error) {
                completion(false, error);
                return;
            }
            GetProfileResponseObject* resp = response;
            
            [GeneralService sharedService].device_token_number = resp.system.telematicsUserId;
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
            
            __weak typeof(self) weakSelf = self;
            [self loadProfileLocally:^{
                [weakSelf loadUserVehicles:completion];
            }];
        }] getProfileLegacy];
    }
}

#pragma mark CarService

- (void)loadUserVehicles:(CompletionBlock)completion {
    [[MainApiRequest requestWithCompletion:^(id response, NSError *error) {
        if (!error && [response isSuccesful]) {
            self.vehicles = ((VehicleResponse *)response).Result;
            NSArray *reversedCars = [[self.vehicles.Cars reverseObjectEnumerator] allObjects];
            self.appModel.vehicleShortData = [reversedCars mutableCopy];
            [CoreDataCoordinator saveCoreDataCoordinatorContext];
            
//            self.vehicles = [((VehicleResponse *)response).Result valueForKey:@"Cars"];
//            NSMutableArray *carsArray = [self.vehicles mutableCopy];
            
//            NSArray *reversedCars = [[carsArray reverseObjectEnumerator] allObjects];
//            self.appModel.vehicleShortData = [reversedCars mutableCopy];
//            [CoreDataCoordinator saveCoreDataCoordinatorContext];
        } else {
            self.vehicles = ((VehicleResponse *)response).Result;
        }
        
        [CoreDataCoordinator saveCoreDataCoordinatorContext];
        [[NSNotificationCenter defaultCenter] postNotificationName:@"updateProfileTableDataNow" object:self];
        [[NSNotificationCenter defaultCenter] postNotificationName:@"updateUserInfo" object:self];
        completion(true, error);
    }] getUserAllVehicles];
}


#pragma mark Login/Logout

- (void)enterUserInApp {
    self.isLoggedOn = YES;
    [[SceneDelegate sceneDelegate] updateRootController];
}

- (void)refreshJWToken:(RegResponse*)login {
    self.jwt_token_number = login.Result.AccessToken.Token;
    self.refresh_token_number = login.Result.RefreshToken;
    self.device_token_number = defaults_object(@"authVirtualDeviceTokenKey");
    [self saveCredentials];
}

- (void)refreshJWToken:(NSString *)jwtToken andRefreshToken:(NSString *)refreshToken {
    self.jwt_token_number = jwtToken;
    self.refresh_token_number = refreshToken;
    self.device_token_number = defaults_object(@"authVirtualDeviceTokenKey");
    [self saveCredentials];
}

- (void)logout {
    PreferencesService.shared.hasRunBefore = NO;
    [PreferencesService.shared resetDashboardStatistics];
    PreferencesService.shared.totalDrivenMileageKm = 0;
    PreferencesService.shared.totalTracksCount = 0;
    
    [TelematicsAppModel MR_deleteAllMatchingPredicate:[NSPredicate predicateWithFormat:@"current_user == 1"]];
    [TelematicsLeaderboardModel MR_deleteAllMatchingPredicate:[NSPredicate predicateWithFormat:@"leaderboard_user == 1"]];
    
    NSUserDefaults* defs = [NSUserDefaults standardUserDefaults];
    [defs removeObjectForKey:@"authBearerTokenKey"];
    [defs removeObjectForKey:@"authBearerRefreshTokenKey"];
    [defs removeObjectForKey:@"authVirtualDeviceTokenKey"];
    
    NSString *appDomain = [[NSBundle mainBundle] bundleIdentifier];
    [defs removePersistentDomainForName:appDomain];
    [defs synchronize];
    
    [[RPEntry instance] stopTracking];
    [[RPEntry instance] logout];
    
    self.isLoggedOn = NO;
    self.jwt_token_number = nil;
    self.refresh_token_number = nil;
    self.device_token_number = nil;
    defaults_set_object(@"userLogOuted", @(YES));
    NSLog(@"%@", [[NSUserDefaults standardUserDefaults] dictionaryRepresentation]);
    
    [Intercom logout];
    
    [[SceneDelegate sceneDelegate] updateRootController];
}

+ (void)alert:(NSString *)getmessage title:(NSString *)getTitle
{    
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:getTitle message:getmessage preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction* ok = [UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil];
    [alertController addAction:ok];
    
    [[SceneDelegate sceneDelegate].rootViewController presentViewController:alertController
                                                                   animated:YES
                                                                 completion:nil];
}

- (void)registerUserIntoIntercom {
    ICMUserAttributes *userAttributes = [ICMUserAttributes new];
    userAttributes.userId = self.device_token_number;
    userAttributes.name = self.appModel.userFullName ? self.appModel.userFullName : @"";
    userAttributes.email = self.appModel.userEmail ? self.appModel.userEmail : @"";
    userAttributes.phone = self.appModel.userPhone ? self.appModel.userPhone : @"";
    
    [Intercom loginUserWithUserAttributes:userAttributes success:^{
        //success
    } failure:^(NSError * _Nonnull error) {
        //failure
    }];
}

@end
