/* 
Copyright (c) 2024 Swift Models Generated from JSON powered by http://www.json4swift.com

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

For support, please feel free to contact me at https://www.linkedin.com/in/syedabsar

*/

import Foundation
public struct DashboardStatisticsResponse : Codable {
	let accelerationsCount : Int?
	let appId : String?
	let averageSpeedKmh : Double?
	let averageSpeedMileh : Double?
	let brakingsCount : Int?
	let companyId : String?
	let corneringsCount : Int?
	let dayDrivingTime : Double?
	let driverTripsCount : Int?
	let drivingTime : Double?
	let instanceId : String?
	let maxSpeedKmh : Double?
	let maxSpeedMileh : Double?
	let mileageKm : Double?
	let mileageMile : Double?
	let nightDrivingTime : Double?
	let otherTripsCount : Int?
	let permissionsLevel : Int?
	let phoneUsageDurationMin : Double?
	let phoneUsageMileageKm : Double?
	let phoneUsageMileageMile : Double?
	let phoneUsageSpeedingDurationMin : Double?
	let phoneUsageSpeedingMileageKm : Double?
	let phoneUsageSpeedingMileageMile : Double?
	let rushHoursDrivingTime : Double?
	let totalSpeedingKm : Double?
	let totalSpeedingMile : Double?
	let tripsCount : Int?
	let trustLevel : Double?
	let userId : String?

	enum CodingKeys: String, CodingKey {

		case accelerationsCount = "AccelerationsCount"
		case appId = "AppId"
		case averageSpeedKmh = "AverageSpeedKmh"
		case averageSpeedMileh = "AverageSpeedMileh"
		case brakingsCount = "BrakingsCount"
		case companyId = "CompanyId"
		case corneringsCount = "CorneringsCount"
		case dayDrivingTime = "DayDrivingTime"
		case driverTripsCount = "DriverTripsCount"
		case drivingTime = "DrivingTime"
		case instanceId = "InstanceId"
		case maxSpeedKmh = "MaxSpeedKmh"
		case maxSpeedMileh = "MaxSpeedMileh"
		case mileageKm = "MileageKm"
		case mileageMile = "MileageMile"
		case nightDrivingTime = "NightDrivingTime"
		case otherTripsCount = "OtherTripsCount"
		case permissionsLevel = "PermissionsLevel"
		case phoneUsageDurationMin = "PhoneUsageDurationMin"
		case phoneUsageMileageKm = "PhoneUsageMileageKm"
		case phoneUsageMileageMile = "PhoneUsageMileageMile"
		case phoneUsageSpeedingDurationMin = "PhoneUsageSpeedingDurationMin"
		case phoneUsageSpeedingMileageKm = "PhoneUsageSpeedingMileageKm"
		case phoneUsageSpeedingMileageMile = "PhoneUsageSpeedingMileageMile"
		case rushHoursDrivingTime = "RushHoursDrivingTime"
		case totalSpeedingKm = "TotalSpeedingKm"
		case totalSpeedingMile = "TotalSpeedingMile"
		case tripsCount = "TripsCount"
		case trustLevel = "TrustLevel"
		case userId = "UserId"
	}

    public init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		accelerationsCount = try values.decodeIfPresent(Int.self, forKey: .accelerationsCount)
		appId = try values.decodeIfPresent(String.self, forKey: .appId)
		averageSpeedKmh = try values.decodeIfPresent(Double.self, forKey: .averageSpeedKmh)
		averageSpeedMileh = try values.decodeIfPresent(Double.self, forKey: .averageSpeedMileh)
		brakingsCount = try values.decodeIfPresent(Int.self, forKey: .brakingsCount)
		companyId = try values.decodeIfPresent(String.self, forKey: .companyId)
		corneringsCount = try values.decodeIfPresent(Int.self, forKey: .corneringsCount)
		dayDrivingTime = try values.decodeIfPresent(Double.self, forKey: .dayDrivingTime)
		driverTripsCount = try values.decodeIfPresent(Int.self, forKey: .driverTripsCount)
		drivingTime = try values.decodeIfPresent(Double.self, forKey: .drivingTime)
		instanceId = try values.decodeIfPresent(String.self, forKey: .instanceId)
		maxSpeedKmh = try values.decodeIfPresent(Double.self, forKey: .maxSpeedKmh)
		maxSpeedMileh = try values.decodeIfPresent(Double.self, forKey: .maxSpeedMileh)
		mileageKm = try values.decodeIfPresent(Double.self, forKey: .mileageKm)
		mileageMile = try values.decodeIfPresent(Double.self, forKey: .mileageMile)
		nightDrivingTime = try values.decodeIfPresent(Double.self, forKey: .nightDrivingTime)
		otherTripsCount = try values.decodeIfPresent(Int.self, forKey: .otherTripsCount)
		permissionsLevel = try values.decodeIfPresent(Int.self, forKey: .permissionsLevel)
		phoneUsageDurationMin = try values.decodeIfPresent(Double.self, forKey: .phoneUsageDurationMin)
		phoneUsageMileageKm = try values.decodeIfPresent(Double.self, forKey: .phoneUsageMileageKm)
		phoneUsageMileageMile = try values.decodeIfPresent(Double.self, forKey: .phoneUsageMileageMile)
		phoneUsageSpeedingDurationMin = try values.decodeIfPresent(Double.self, forKey: .phoneUsageSpeedingDurationMin)
		phoneUsageSpeedingMileageKm = try values.decodeIfPresent(Double.self, forKey: .phoneUsageSpeedingMileageKm)
		phoneUsageSpeedingMileageMile = try values.decodeIfPresent(Double.self, forKey: .phoneUsageSpeedingMileageMile)
		rushHoursDrivingTime = try values.decodeIfPresent(Double.self, forKey: .rushHoursDrivingTime)
		totalSpeedingKm = try values.decodeIfPresent(Double.self, forKey: .totalSpeedingKm)
		totalSpeedingMile = try values.decodeIfPresent(Double.self, forKey: .totalSpeedingMile)
		tripsCount = try values.decodeIfPresent(Int.self, forKey: .tripsCount)
		trustLevel = try values.decodeIfPresent(Double.self, forKey: .trustLevel)
		userId = try values.decodeIfPresent(String.self, forKey: .userId)
	}

}
