//
//  SceneDelegate.h
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 18/08/2025.
//

#import <UIKit/UIKit.h>

@interface SceneDelegate : UIResponder <UIWindowSceneDelegate>

@property (strong, nonatomic) UIWindow * window;

+ (SceneDelegate*)sceneDelegate;
- (void)updateRootController;
- (UIViewController *)rootViewController;
- (UIViewController *)topViewController:(UIViewController *)controller;
- (UIWindow *)currentWindow;
- (UIWindow *)currentForegroundWindow;

@end

