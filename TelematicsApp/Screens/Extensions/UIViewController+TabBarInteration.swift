//
//  UIViewController+TabBarInteration.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 07/07/2025.
//  Copyright © 2025 DATA MOTION PTE. LTD. All rights reserved.
//

import UIKit

extension UIViewController {
    
    func enableTabBarItems() {
        self.tabBarController?.tabBar.isUserInteractionEnabled = true
    }
    
    func disableTabBarItems() {
        self.tabBarController?.tabBar.isUserInteractionEnabled = false
    }
    
}
