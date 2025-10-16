//
//  TelematicsRecordMode.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 17/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

@objc
public enum TelematicsRecordMode: Int {
    case disabled
    case shiftMode
    case onDemand
    case alwaysOn
    
    var localizedTitle: String {
        switch self {
        case .disabled:
            return localizeString("Disabled")
        case .shiftMode:
            return localizeString("ShiftMode")
        case .onDemand:
            return localizeString("OnDemand")
        case .alwaysOn:
            return localizeString("AlwaysOn")
        }
    }
}
