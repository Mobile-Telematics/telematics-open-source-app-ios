/* 
Copyright (c) 2024 Swift Models Generated from JSON powered by http://www.json4swift.com

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

For support, please feel free to contact me at https://www.linkedin.com/in/syedabsar

*/

import Foundation

public struct DashboardStatisticsDataResponse : Codable {
    let currentDailySafetyScore : [SafetyScoreResponse]?
    let currentSafetyScore : [SafetyScoreResponse]?
    let currentYearEcoScore : [EcoScoreResponse]?
    let currentYearStatistics : [DashboardStatisticsResponse]?
	let lastMonthStatistics : [DashboardStatisticsResponse]?
	let lastWeekStatistics : [DashboardStatisticsResponse]?
	let lastYearStatistics : [DashboardStatisticsResponse]?
	let latestTrip : LatestTripResponse?
	let leaderboard : LeaderboardResponse?
    let driveCoins: [DriveCoinsResponse]?

	enum CodingKeys: String, CodingKey {

		case currentDailySafetyScore = "current_daily_safety_score"
		case currentSafetyScore = "current_safety_score"
		case currentYearEcoScore = "current_year_eco_score"
		case currentYearStatistics = "current_year_statistics"
		case lastMonthStatistics = "last_month_statistics"
		case lastWeekStatistics = "last_week_statistics"
		case lastYearStatistics = "last_year_statistics"
		case latestTrip = "latest_trip"
		case leaderboard = "leaderboard"
        case driveCoins = "drivecoins"
	}

    public init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
        currentDailySafetyScore = try values.decodeIfPresent([SafetyScoreResponse].self, forKey: .currentDailySafetyScore)
        currentSafetyScore = try values.decodeIfPresent([SafetyScoreResponse].self, forKey: .currentSafetyScore)
        currentYearEcoScore = try values.decodeIfPresent([EcoScoreResponse].self, forKey: .currentYearEcoScore)
        currentYearStatistics = try values.decodeIfPresent([DashboardStatisticsResponse].self, forKey: .currentYearStatistics)
        lastMonthStatistics = try values.decodeIfPresent([DashboardStatisticsResponse].self, forKey: .lastMonthStatistics)
        lastWeekStatistics = try values.decodeIfPresent([DashboardStatisticsResponse].self, forKey: .lastWeekStatistics)
        lastYearStatistics = try values.decodeIfPresent([DashboardStatisticsResponse].self, forKey: .lastYearStatistics)
        latestTrip = try values.decodeIfPresent(LatestTripResponse.self, forKey: .latestTrip)
		leaderboard = try values.decodeIfPresent(LeaderboardResponse.self, forKey: .leaderboard)
        driveCoins = try values.decodeIfPresent([DriveCoinsResponse].self, forKey: .driveCoins)
	}

}
