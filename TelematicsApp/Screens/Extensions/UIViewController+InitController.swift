//
//  UIViewController+InitController.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/07/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import UIKit

extension UIViewController {
    
    enum StoryboardName: String {
        case dashboard = "DashboardMain"
        case unsupportedVersion = "UnsupportedVersion"
        case expiredSession = "ExpiredSession"
        case strictMode = "StrictMode"
    }
    
    static func initViewController(
        from: StoryboardName
    ) -> Self?  {
        let storyboard = UIStoryboard(
            name: from.rawValue,
            bundle: nil
        )
        let identifier = String(describing: self)
        let controller = storyboard.instantiateViewController(
            withIdentifier: identifier
        ) as? Self
        return controller
    }
}
