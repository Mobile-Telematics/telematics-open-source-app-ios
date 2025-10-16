//
//  TripData.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation
public struct TripDataResponse : Codable {
    let addresses: Addresses?
    let incomingTrackToken: String?
    let tags: [TripTag]?
    let transportType: TransportType?
    let unitSystem: String?
    private let endDateString: String?
    private let startDateString: String?
    
    var endDate: Date? {
        guard let endDateString else { return nil }
        return Date.dateISO8601String(string: endDateString)
    }
    
    var startDate: Date? {
        guard let startDateString else { return nil }
        return Date.dateISO8601String(string: startDateString)
    }
    
    var startAddress: String {
        var start = ""
        if let startCity = addresses?.start?.parts?.city, !startCity.isEmpty {
            start = startCity
        }
        
        if let streetStart = addresses?.start?.parts?.street, !streetStart.isEmpty {
            start = start + ", \(streetStart)"
        }
        return start
    }
    
    var endAddress: String {
        var end = ""
        if let endCity = addresses?.end?.parts?.city, !endCity.isEmpty {
            end = endCity
        }
        
        if let streetEnd = addresses?.end?.parts?.street, !streetEnd.isEmpty {
            end = end + ", \(streetEnd)"
        }
        return end
    }
    
    enum CodingKeys: String, CodingKey {
        case addresses = "Addresses"
        case endDateString = "EndDate"
        case incomingTrackToken = "IncomingTrackToken"
        case startDateString = "StartDate"
        case tags = "Tags"
        case transportType = "TransportType"
        case unitSystem = "UnitSystem"
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        addresses = try values.decodeIfPresent(Addresses.self, forKey: .addresses)
        endDateString = try values.decodeIfPresent(String.self, forKey: .endDateString)
        incomingTrackToken = try values.decodeIfPresent(String.self, forKey: .incomingTrackToken)
        startDateString = try values.decodeIfPresent(String.self, forKey: .startDateString)
        tags = try values.decodeIfPresent([TripTag].self, forKey: .tags)
        transportType = try values.decodeIfPresent(TransportType.self, forKey: .transportType)
        unitSystem = try values.decodeIfPresent(String.self, forKey: .unitSystem)
    }

}
