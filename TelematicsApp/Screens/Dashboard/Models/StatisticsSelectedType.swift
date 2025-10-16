//
//  DashboardStatisticsState.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 14/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

public enum StatisticsSelectedType: Int, CaseIterable {
    case overall, acceleration, braking, phoneUsage, speeding, cornering
    
    var text: String {
        switch self {
        case .overall:
            return localizeString("dash_overall")
        case .acceleration:
            return localizeString("dash_acceleration")
        case .braking:
            return localizeString("dash_braking")
        case .phoneUsage:
            return localizeString("dash_phone")
        case .speeding:
            return localizeString("dash_speeding")
        case .cornering:
            return localizeString("dash_cornering")
        }
    }
    
    func next() -> StatisticsSelectedType {
        switch self {
        case .overall:
            return .acceleration
        case .acceleration:
            return .braking
        case .braking:
            return .phoneUsage
        case .phoneUsage:
            return .speeding
        case .speeding:
            return .cornering
        case .cornering:
            return .overall
        }
    }
    
    func previous() -> StatisticsSelectedType {
        switch self {
        case .overall:
            return .cornering
        case .acceleration:
            return .overall
        case .braking:
            return .acceleration
        case .phoneUsage:
            return .braking
        case .speeding:
            return .phoneUsage
        case .cornering:
            return .speeding
        }
    }
}
