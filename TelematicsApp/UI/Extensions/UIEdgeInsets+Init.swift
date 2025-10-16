//
//  UIEdgeInsets+Init.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/07/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import UIKit

public enum UIEdgeInsetsParams {
    case all(value: CGFloat)
    case horizontal(value: CGFloat)
    case vertical(value: CGFloat)
    case top(value: CGFloat)
    case left(value: CGFloat)
    case right(value: CGFloat)
    case bottom(value: CGFloat)
    case none
}

extension UIEdgeInsets {
    
    init(_ params: UIEdgeInsetsParams) {
        switch params {
        case .all(let value):
            self.init(top: value, left: value, bottom: value, right: value)
        case .horizontal(let value):
            self.init(top: 0, left: value, bottom: 0, right: value)
        case .vertical(let value):
            self.init(top: value, left: 0, bottom: value, right: 0)
        case .top(let value):
            self.init(top: value, left: 0, bottom: 0, right: 0)
        case .left(let value):
            self.init(top: 0, left: value, bottom: 0, right: 0)
        case .right(let value):
            self.init(top: 0, left: 0, bottom: 0, right: value)
        case .bottom(let value):
            self.init(top: 0, left: 0, bottom: value, right: 0)
        case .none:
            self.init(top: 0, left: 0, bottom: 0, right: 0)
        }
    }
    
}
