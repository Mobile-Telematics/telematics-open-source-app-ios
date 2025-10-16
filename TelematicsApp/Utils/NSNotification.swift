//
//  NSNotification.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 10/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import UIKit

extension NSNotification {
    
    var keyboardSize: CGRect {
        let keyboardValue = self.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue
        if let value = keyboardValue {
            return value.cgRectValue
        }
        return CGRect.zero
    }
}
