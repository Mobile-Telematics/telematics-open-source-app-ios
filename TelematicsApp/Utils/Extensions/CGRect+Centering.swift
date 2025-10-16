//
//  CGRect+Centering.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 12/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

extension CGRect {
    var center: CGPoint { return CGPoint(x: midX, y: midY) }
    var bottomCenter: CGPoint { return CGPoint(x: midX, y: maxY) }
}
