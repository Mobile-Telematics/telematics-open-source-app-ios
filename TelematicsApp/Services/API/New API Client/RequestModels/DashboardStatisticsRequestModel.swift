//
//  DashboardStatisticsRequestModel.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

public struct DashboardStatisticsRequestModel: RequestParametersConvertible {
    let currentYearStatistics: Bool
    let lastYearStatistics: Bool
    let lastWeekStatistics: Bool
    let leaderboard: Bool
    let currentSafetyScore: Bool
    let currentDailySafetyScore: Bool
    let lastMonthStatistics: Bool
    let currentYearEcoScore: Bool
    let latestTrip: Bool
    let drivecoins: Bool
    
    public static func allServices() -> DashboardStatisticsRequestModel {
        DashboardStatisticsRequestModel(
            currentYearStatistics: true,
            lastYearStatistics: true,
            lastWeekStatistics: true,
            leaderboard: true,
            currentSafetyScore: true,
            currentDailySafetyScore: true,
            lastMonthStatistics: true,
            currentYearEcoScore: true,
            latestTrip: true,
            drivecoins: true
        )
    }
    
    public func asParameters() -> [String: Any] {
        [
            "services": [
                "current_year_statistics": currentYearStatistics,
                "last_year_statistics": lastYearStatistics,
                "last_week_statistics": lastWeekStatistics,
                "leaderboard": leaderboard,
                "current_safety_score": currentSafetyScore,
                "current_daily_safety_score": currentDailySafetyScore,
                "last_month_statistics": lastMonthStatistics,
                "current_year_eco_score": currentYearEcoScore,
                "latest_trip": latestTrip,
                "drivecoins": drivecoins
            ]
        ]
    }
}
