/* 
Copyright (c) 2024 Swift Models Generated from JSON powered by http://www.json4swift.com

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

For support, please feel free to contact me at https://www.linkedin.com/in/syedabsar

*/

import Foundation
public struct TripStatisticsResponse : Codable {
	let accelerationsCount : Double?
	let averageSpeed : Double?
	let brakingsCount : Double?
	let corneringsCount : Double?
	let dayHours : Double?
	let durationMinutes : Double?
	let highSpeedingMileage : Double?
	let maxSpeed : Double?
	let midSpeedingMileage : Double?
	let mileageMiles : Double?
	let nightHours : Double?
	let phoneUsageDurationMinutes : Double?
	let phoneUsageMileage : Double?
	let phoneUsageWithSpeedingDurationMinutes : Double?
	let phoneUsageWithSpeedingMileage : Double?
	let rushHours : Double?
	let totalSpeedingMileage : Double?
    
    var mileageText: String? {
        if UserDefaults.standard.bool(forKey: "needDistanceInMiles") {
            let miles = mileageMiles?.rounded(toPlaces: 1) ?? 0
            return "\(miles) " + localizeString("mi")
        }
        
        let kms = mileageMiles?.convert(from: .miles, to: .kilometers).rounded(toPlaces: 1) ?? 0
        return "\(kms) " + localizeString("km")
    }

	enum CodingKeys: String, CodingKey {

		case accelerationsCount = "AccelerationsCount"
		case averageSpeed = "AverageSpeed"
		case brakingsCount = "BrakingsCount"
		case corneringsCount = "CorneringsCount"
		case dayHours = "DayHours"
		case durationMinutes = "DurationMinutes"
		case highSpeedingMileage = "HighSpeedingMileage"
		case maxSpeed = "MaxSpeed"
		case midSpeedingMileage = "MidSpeedingMileage"
		case mileageMiles = "Mileage"
		case nightHours = "NightHours"
		case phoneUsageDurationMinutes = "PhoneUsageDurationMinutes"
		case phoneUsageMileage = "PhoneUsageMileage"
		case phoneUsageWithSpeedingDurationMinutes = "PhoneUsageWithSpeedingDurationMinutes"
		case phoneUsageWithSpeedingMileage = "PhoneUsageWithSpeedingMileage"
		case rushHours = "RushHours"
		case totalSpeedingMileage = "TotalSpeedingMileage"
	}

    public init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		accelerationsCount = try values.decodeIfPresent(Double.self, forKey: .accelerationsCount)
		averageSpeed = try values.decodeIfPresent(Double.self, forKey: .averageSpeed)
		brakingsCount = try values.decodeIfPresent(Double.self, forKey: .brakingsCount)
		corneringsCount = try values.decodeIfPresent(Double.self, forKey: .corneringsCount)
		dayHours = try values.decodeIfPresent(Double.self, forKey: .dayHours)
		durationMinutes = try values.decodeIfPresent(Double.self, forKey: .durationMinutes)
		highSpeedingMileage = try values.decodeIfPresent(Double.self, forKey: .highSpeedingMileage)
		maxSpeed = try values.decodeIfPresent(Double.self, forKey: .maxSpeed)
		midSpeedingMileage = try values.decodeIfPresent(Double.self, forKey: .midSpeedingMileage)
        mileageMiles = try values.decodeIfPresent(Double.self, forKey: .mileageMiles)
		nightHours = try values.decodeIfPresent(Double.self, forKey: .nightHours)
		phoneUsageDurationMinutes = try values.decodeIfPresent(Double.self, forKey: .phoneUsageDurationMinutes)
		phoneUsageMileage = try values.decodeIfPresent(Double.self, forKey: .phoneUsageMileage)
		phoneUsageWithSpeedingDurationMinutes = try values.decodeIfPresent(Double.self, forKey: .phoneUsageWithSpeedingDurationMinutes)
		phoneUsageWithSpeedingMileage = try values.decodeIfPresent(Double.self, forKey: .phoneUsageWithSpeedingMileage)
		rushHours = try values.decodeIfPresent(Double.self, forKey: .rushHours)
		totalSpeedingMileage = try values.decodeIfPresent(Double.self, forKey: .totalSpeedingMileage)
	}

}
