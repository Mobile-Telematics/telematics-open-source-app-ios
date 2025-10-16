//
//  DriveCoinsResponse.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 25/02/2025.
//  Copyright © 2025 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

public struct DriveCoinsResponse : Codable {
    let deviceToken : String?
    let totalEarnedCoins : Double?
    let acquiredCoins : Double?

    enum CodingKeys: String, CodingKey {

        case deviceToken = "DeviceToken"
        case totalEarnedCoins = "TotalEarnedCoins"
        case acquiredCoins = "AcquiredCoins"
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        deviceToken = try values.decodeIfPresent(String.self, forKey: .deviceToken)
        totalEarnedCoins = try values.decodeIfPresent(Double.self, forKey: .totalEarnedCoins)
        acquiredCoins = try values.decodeIfPresent(Double.self, forKey: .acquiredCoins)
    }

}
