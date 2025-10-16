//
//  CoreTabBarController.m
//  TelematicsApp
//
//  Created by DATA MOTION PTE. LTD. on 14.05.21.
//  Copyright © 2021 DATA MOTION PTE. LTD. All rights reserved.
//

#import "CoreTabBarController.h"
#import "Helpers.h"
#import "FeedViewController.h"
#import "LeaderboardViewCtrl.h"
#import "TelematicsApp-Swift.h"
#import "DriveCoinsViewController.h"
#import "ProfileViewController.h"

@interface CoreTabBarController ()
@end

@implementation CoreTabBarController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.delegate = self;
    
    self.tabBar.backgroundColor = [Color tabBarUnselectedColor];
    NSDictionary *attributes = [NSDictionary dictionaryWithObjectsAndKeys:[Color buttonGrayTextColor], NSForegroundColorAttributeName, nil];
    [[UITabBarItem appearance] setTitleTextAttributes:attributes forState:UIControlStateNormal];
    
    NSDictionary *selectedAttribute = [NSDictionary dictionaryWithObjectsAndKeys:[Color officialWhiteColor], NSForegroundColorAttributeName, nil];
    [[UITabBarItem appearance] setTitleTextAttributes:selectedAttribute forState:UIControlStateSelected];
        
    NSMutableArray *viewControllers = [NSMutableArray array];
    
    NSUInteger maxIndex = MAX(MAX(MAX(MAX([[BaseConfigurator sharedInstance].dashboardTabBarNumber intValue],
                                          [[BaseConfigurator sharedInstance].feedTabBarNumber intValue]),
                                          [[BaseConfigurator sharedInstance].leaderboardTabBarNumber intValue]),
                                          [[BaseConfigurator sharedInstance].rewardsTabBarNumber intValue]),
                                          [[BaseConfigurator sharedInstance].profileTabBarNumber intValue]);
    
    for (NSUInteger i = 0; i <= maxIndex; i++) {
        [viewControllers addObject:[NSNull null]];
    }
    
    UIStoryboard *feedStoryboard = [UIStoryboard storyboardWithName:@"Feed" bundle:nil];
    FeedViewController *feedVC = [feedStoryboard instantiateInitialViewController];
    feedVC.tabBarItem = [[UITabBarItem alloc] initWithTitle:localizeString(@"feed_title")
                                                      image:[[UIImage imageNamed:@"feed_unselected"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]
                                              selectedImage:[[UIImage imageNamed:@"feed_selected"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
    
    viewControllers[[[BaseConfigurator sharedInstance].feedTabBarNumber intValue]] = feedVC;
    
    UIStoryboard *leaderboardStoryboard = [UIStoryboard storyboardWithName:@"Leaderboard" bundle:nil];
    LeaderboardViewCtrl *leaderboardVC = [leaderboardStoryboard instantiateInitialViewController];
    leaderboardVC.tabBarItem = [[UITabBarItem alloc] initWithTitle:localizeString(@"leaderboard_title")
                                                             image:[[UIImage imageNamed:@"network_unselected"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]
                                                     selectedImage:[[UIImage imageNamed:@"network_selected"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
    viewControllers[[[BaseConfigurator sharedInstance].leaderboardTabBarNumber intValue]] = leaderboardVC;
    
    UIStoryboard *dashboardStoryboard = [UIStoryboard storyboardWithName:@"DashboardMain" bundle:nil];
    DashboardViewController *dashboardVC = [dashboardStoryboard instantiateInitialViewController];
    dashboardVC.tabBarItem = [[UITabBarItem alloc] initWithTitle:localizeString(@"dashboard_title")
                                                           image:[[UIImage imageNamed:@"dashboard_unselected"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]
                                                   selectedImage:[[UIImage imageNamed:@"dashboard_selected"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
    viewControllers[[[BaseConfigurator sharedInstance].dashboardTabBarNumber intValue]] = dashboardVC;
    
    UIStoryboard *rewardStoryboard = [UIStoryboard storyboardWithName:@"Rewards" bundle:nil];
    DriveCoinsViewController *rewardsVC = [rewardStoryboard instantiateInitialViewController];
    rewardsVC.tabBarItem = [[UITabBarItem alloc] initWithTitle:localizeString(@"rewards_title")
                                                         image:[[UIImage imageNamed:@"rewards_unselected"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]
                                                 selectedImage:[[UIImage imageNamed:@"rewards_selected"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
    viewControllers[[[BaseConfigurator sharedInstance].rewardsTabBarNumber intValue]] = rewardsVC;
    
    UIStoryboard *profileStoryboard = [UIStoryboard storyboardWithName:@"Profile" bundle:nil];
    ProfileViewController *profileVC = [profileStoryboard instantiateInitialViewController];
    profileVC.tabBarItem = [[UITabBarItem alloc] initWithTitle:localizeString(@"profile_title")
                                                         image:[[UIImage imageNamed:@"profile_unselected"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]
                                                 selectedImage:[[UIImage imageNamed:@"profile_selected"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
    viewControllers[[[BaseConfigurator sharedInstance].profileTabBarNumber intValue]] = profileVC;
    
    [viewControllers removeObjectIdenticalTo:[NSNull null]];
    self.viewControllers = viewControllers;

    self.tabBar.tintColor = [Color officialWhiteColor];
    self.tabBar.unselectedItemTintColor = [Color buttonGrayTextColor];
    
    [self setSelectedIndex:[[BaseConfigurator sharedInstance].mainTabBarNumber intValue]];
}

- (void)tabBarController:(UITabBarController *)tabBarController didSelectViewController:(UIViewController *)viewController{
    [HapticHelper generateFeedback:FeedbackTypeImpactLight];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

@end
