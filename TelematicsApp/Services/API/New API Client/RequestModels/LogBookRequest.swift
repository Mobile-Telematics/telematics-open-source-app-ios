//
//  LogBookRequest.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 29/05/2025.
//  Copyright © 2025 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

enum LogBookUnit: String, CaseIterable {
    case metric, imperial
    
    var localizedDescription: String {
        switch self {
        case .metric:
            return "Metric"
        case .imperial:
            return "Imperial"
        }
    }
}

enum LogBookDateFormat: String, CaseIterable {
    case standard, iso, us, eu
    
    var localizedDescription: String {
        switch self {
        case .standard:
            return "Standard"
        case .iso:
            return "ISO"
        case .us:
            return "US"
        case .eu:
            return "EU"
        }
    }
}

enum LogBookReportFormat: String, CaseIterable {
    case csv
    
    var localizedDescription: String {
        switch self {
        case .csv:
            return "CSV"
        }
    }
}

enum LogBookTypeOfReport: String, CaseIterable {
    case detailed = "detailed"
    case dailySummary = "daily_summary"
    
    var localizedDescription: String {
        switch self {
        case .detailed:
            return "Detailed"
        case .dailySummary:
            return "Daily Summary"
        }
    }
}

public struct LogBookRequest: RequestParametersConvertible {
    let email: String
    let startDate: Date
    let endDate: Date
    let units: LogBookUnit
    let dateFormat: LogBookDateFormat
    let reportFormat: LogBookReportFormat
    let typeOfReport: LogBookTypeOfReport
    
    func asParameters() -> [String : Any] {
        [
            "ToEmail": email,
            "StartDate": startDate.isoString,
            "EndDate": endDate.isoString,
            "Units": units.rawValue,
            "DateFormat": dateFormat.rawValue,
            "ReportFormat": reportFormat.rawValue,
            "TypeOfReport": typeOfReport.rawValue
        ]
    }
    
}
