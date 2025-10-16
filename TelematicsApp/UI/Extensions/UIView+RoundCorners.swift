//
//  UIView+RoundCorners.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 06/09/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import UIKit

extension UIView {
    func roundCorners(maskedCorners: [MaskedCorners], radius: CGFloat) {
        layer.cornerRadius = radius
        var mask = CACornerMask()
        maskedCorners.forEach {
            mask.insert($0.cornerMask)
        }
        layer.maskedCorners = mask
    }
}

public enum MaskedCorners: CaseIterable {
    case topLeft
    case topRight
    case bottomLeft
    case bottomRight
    
    var cornerMask: CACornerMask {
        switch self {
        case .topLeft:
            return .layerMinXMinYCorner
        case .topRight:
            return .layerMaxXMinYCorner
        case .bottomLeft:
            return .layerMinXMaxYCorner
        case .bottomRight:
            return .layerMaxXMaxYCorner
        }
    }
}
