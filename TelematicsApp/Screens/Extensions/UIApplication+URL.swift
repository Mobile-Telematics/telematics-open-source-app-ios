//
//  UIApplication+URL.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 08/07/2025.
//  Copyright © 2025 DATA MOTION PTE. LTD. All rights reserved.
//

import UIKit

extension UIApplication {
    
    @objc
    public func openURL(
        url: URL,
        withOptions options: [OpenExternalURLOptionsKey : Any] = [:]
    ) {
        DispatchService.dispatchAsyncOperation {
            guard UIApplication.shared.canOpenURL(url) else {
                return
            }
            UIApplication.shared.open(url, options: options)
        }
    }
    
    @objc
    public func openApplicationSettings() {
        DispatchService.dispatchAsyncOperation {
            guard
                let settingsUrl = URL(string: UIApplication.openSettingsURLString),
                UIApplication.shared.canOpenURL(settingsUrl)
            else {
                return
            }
            UIApplication.shared.open(settingsUrl, options: [:])
        }
    }
    
    @objc
    public func openAppStore() {
        guard let appStoreAppId = MainConfigurator.sharedInstance().appStoreAppId else {
            return
        }
        
        let urlString = "itms-apps://apple.com/app/id\(appStoreAppId)"
        
        guard let url = URL(string: urlString) else {
            return
        }
        DispatchService.dispatchAsyncOperation {
            guard UIApplication.shared.canOpenURL(url) else {
                return
            }
            UIApplication.shared.open(url, options: [:])
        }
    }
    
}
