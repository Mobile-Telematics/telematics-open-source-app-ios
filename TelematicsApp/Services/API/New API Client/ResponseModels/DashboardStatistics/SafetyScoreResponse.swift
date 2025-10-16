/* 
Copyright (c) 2024 Swift Models Generated from JSON powered by http://www.json4swift.com

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

For support, please feel free to contact me at https://www.linkedin.com/in/syedabsar

*/

import Foundation
public struct SafetyScoreResponse : Codable {
	let accelerationScore : Double?
	let appId : String?
	let brakingScore : Double?
	let calcDate : String?
	let companyId : String?
	let corneringScore : Double?
	let instanceId : String?
	let permissionsLevel : Int?
	let phoneUsageScore : Double?
	let safetyScore : Double?
	let speedingScore : Double?
	let trustLevel : Double?
	let userId : String?
    
    init(
        accelerationScore: Double?,
        appId: String?,
        brakingScore: Double?,
        calcDate: String?,
        companyId: String?,
        corneringScore: Double?,
        instanceId: String?,
        permissionsLevel: Int?,
        phoneUsageScore: Double?,
        safetyScore: Double?,
        speedingScore: Double?,
        trustLevel: Double?,
        userId: String?
    ) {
        self.accelerationScore = accelerationScore
        self.appId = appId
        self.brakingScore = brakingScore
        self.calcDate = calcDate
        self.companyId = companyId
        self.corneringScore = corneringScore
        self.instanceId = instanceId
        self.permissionsLevel = permissionsLevel
        self.phoneUsageScore = phoneUsageScore
        self.safetyScore = safetyScore
        self.speedingScore = speedingScore
        self.trustLevel = trustLevel
        self.userId = userId
    }

	enum CodingKeys: String, CodingKey {

		case accelerationScore = "AccelerationScore"
		case appId = "AppId"
		case brakingScore = "BrakingScore"
		case calcDate = "CalcDate"
		case companyId = "CompanyId"
		case corneringScore = "CorneringScore"
		case instanceId = "InstanceId"
		case permissionsLevel = "PermissionsLevel"
		case phoneUsageScore = "PhoneUsageScore"
		case safetyScore = "SafetyScore"
		case speedingScore = "SpeedingScore"
		case trustLevel = "TrustLevel"
		case userId = "UserId"
	}

    public init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		accelerationScore = try values.decodeIfPresent(Double.self, forKey: .accelerationScore)
		appId = try values.decodeIfPresent(String.self, forKey: .appId)
		brakingScore = try values.decodeIfPresent(Double.self, forKey: .brakingScore)
		calcDate = try values.decodeIfPresent(String.self, forKey: .calcDate)
		companyId = try values.decodeIfPresent(String.self, forKey: .companyId)
		corneringScore = try values.decodeIfPresent(Double.self, forKey: .corneringScore)
		instanceId = try values.decodeIfPresent(String.self, forKey: .instanceId)
		permissionsLevel = try values.decodeIfPresent(Int.self, forKey: .permissionsLevel)
		phoneUsageScore = try values.decodeIfPresent(Double.self, forKey: .phoneUsageScore)
		safetyScore = try values.decodeIfPresent(Double.self, forKey: .safetyScore)
		speedingScore = try values.decodeIfPresent(Double.self, forKey: .speedingScore)
		trustLevel = try values.decodeIfPresent(Double.self, forKey: .trustLevel)
		userId = try values.decodeIfPresent(String.self, forKey: .userId)
	}

}

extension Array where Element == SafetyScoreResponse {
    
    func last14DaysScores() -> [SafetyScoreResponse] {
        let calendar = Calendar.current
        let today = Date()
        
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.timeZone = TimeZone(secondsFromGMT: 0)
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "yyyy-MM-dd"
        outputFormatter.locale = Locale(identifier: "en_US_POSIX")
        outputFormatter.timeZone = TimeZone(secondsFromGMT: 0)

        let last14Days: [String] = (0..<14).compactMap {
            guard let date = calendar.date(byAdding: .day, value: -$0, to: today) else { return nil }
            return outputFormatter.string(from: date)
        }
        
        var scoresDict: [String: SafetyScoreResponse] = [:]
        for score in self {
            if let dateString = score.calcDate, let date = dateFormatter.date(from: dateString) {
                let formattedDate = outputFormatter.string(from: date)
                if last14Days.contains(formattedDate) {
                    scoresDict[formattedDate] = score
                }
            }
        }
        
        let result: [SafetyScoreResponse] = last14Days.map { date in
            scoresDict[date] ?? SafetyScoreResponse(
                accelerationScore: 0,
                appId: self.first?.appId,
                brakingScore: 0,
                calcDate: date,
                companyId: self.first?.companyId,
                corneringScore: 0,
                instanceId: self.first?.instanceId,
                permissionsLevel: 0,
                phoneUsageScore: 0,
                safetyScore: 0,
                speedingScore: 0,
                trustLevel: 0,
                userId: self.first?.userId
            )
        }

        return result.reversed()
    }
    
}
