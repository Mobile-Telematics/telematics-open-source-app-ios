//
//  UIApplication+rootVC.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 08/07/2025.
//  Copyright © 2025 DATA MOTION PTE. LTD. All rights reserved.
//

import UIKit

extension UIApplication {
    
    class func currentWindow() -> UIWindow? {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            return nil
        }
        
        return windowScene.windows.first
    }
    
    class func currentForegroundWindow() -> UIWindow? {
        let scene = UIApplication.shared.connectedScenes.first(
            where: { $0.activationState == .foregroundActive }
        )
        
        guard let windowScene = scene as? UIWindowScene else {
            return nil
        }
        
        return windowScene.windows.first
    }
    
    class func rootViewController() -> UIViewController? {
        UIApplication.currentWindow()?.rootViewController
    }
    
    class func topViewController(
        controller: UIViewController? = UIApplication.rootViewController()
    ) -> UIViewController? {
        if let navigationController = controller as? UINavigationController {
            return topViewController(controller: navigationController.visibleViewController)
        }
        if let tabController = controller as? UITabBarController {
            if let selected = tabController.selectedViewController {
                return topViewController(controller: selected)
            }
        }
        if let presented = controller?.presentedViewController {
            return topViewController(controller: presented)
        }
        return controller
    }
    
}


