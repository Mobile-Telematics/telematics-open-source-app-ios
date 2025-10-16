/* 
Copyright (c) 2024 Swift Models Generated from JSON powered by http://www.json4swift.com

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

For support, please feel free to contact me at https://www.linkedin.com/in/syedabsar

*/

import Foundation
public struct LeaderboardResponse : Codable {
	let accelerationPerc : Double?
	let accelerationPlace : Int?
	let accelerationScore : Double?
	let decelerationPerc : Double?
	let decelerationPlace : Int?
	let decelerationScore : Double?
	let deviceToken : String?
	let distance : Double?
	let distancePlace : Int?
	let distractionPerc : Double?
	let distractionPlace : Int?
	let distractionScore : Double?
	let duration : Double?
	let durationPlace : Int?
	let firstName : String?
	let image : String?
	let lastName : String?
	let nickname : String?
	let perc : Double?
	let place : Int?
	let score : Double?
	let speedingPerc : Double?
	let speedingPlace : Int?
	let speedingScore : Double?
	let trips : Int?
	let tripsPlace : Int?
	let turnPerc : Double?
	let turnPlace : Int?
	let turnScore : Double?
	let usersNumber : Int?

	enum CodingKeys: String, CodingKey {

		case accelerationPerc = "AccelerationPerc"
		case accelerationPlace = "AccelerationPlace"
		case accelerationScore = "AccelerationScore"
		case decelerationPerc = "DecelerationPerc"
		case decelerationPlace = "DecelerationPlace"
		case decelerationScore = "DecelerationScore"
		case deviceToken = "DeviceToken"
		case distance = "Distance"
		case distancePlace = "DistancePlace"
		case distractionPerc = "DistractionPerc"
		case distractionPlace = "DistractionPlace"
		case distractionScore = "DistractionScore"
		case duration = "Duration"
		case durationPlace = "DurationPlace"
		case firstName = "FirstName"
		case image = "Image"
		case lastName = "LastName"
		case nickname = "Nickname"
		case perc = "Perc"
		case place = "Place"
		case score = "Score"
		case speedingPerc = "SpeedingPerc"
		case speedingPlace = "SpeedingPlace"
		case speedingScore = "SpeedingScore"
		case trips = "Trips"
		case tripsPlace = "TripsPlace"
		case turnPerc = "TurnPerc"
		case turnPlace = "TurnPlace"
		case turnScore = "TurnScore"
		case usersNumber = "UsersNumber"
	}

    public init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		accelerationPerc = try values.decodeIfPresent(Double.self, forKey: .accelerationPerc)
		accelerationPlace = try values.decodeIfPresent(Int.self, forKey: .accelerationPlace)
		accelerationScore = try values.decodeIfPresent(Double.self, forKey: .accelerationScore)
		decelerationPerc = try values.decodeIfPresent(Double.self, forKey: .decelerationPerc)
		decelerationPlace = try values.decodeIfPresent(Int.self, forKey: .decelerationPlace)
		decelerationScore = try values.decodeIfPresent(Double.self, forKey: .decelerationScore)
		deviceToken = try values.decodeIfPresent(String.self, forKey: .deviceToken)
		distance = try values.decodeIfPresent(Double.self, forKey: .distance)
		distancePlace = try values.decodeIfPresent(Int.self, forKey: .distancePlace)
		distractionPerc = try values.decodeIfPresent(Double.self, forKey: .distractionPerc)
		distractionPlace = try values.decodeIfPresent(Int.self, forKey: .distractionPlace)
		distractionScore = try values.decodeIfPresent(Double.self, forKey: .distractionScore)
		duration = try values.decodeIfPresent(Double.self, forKey: .duration)
		durationPlace = try values.decodeIfPresent(Int.self, forKey: .durationPlace)
		firstName = try values.decodeIfPresent(String.self, forKey: .firstName)
		image = try values.decodeIfPresent(String.self, forKey: .image)
		lastName = try values.decodeIfPresent(String.self, forKey: .lastName)
		nickname = try values.decodeIfPresent(String.self, forKey: .nickname)
		perc = try values.decodeIfPresent(Double.self, forKey: .perc)
		place = try values.decodeIfPresent(Int.self, forKey: .place)
		score = try values.decodeIfPresent(Double.self, forKey: .score)
		speedingPerc = try values.decodeIfPresent(Double.self, forKey: .speedingPerc)
		speedingPlace = try values.decodeIfPresent(Int.self, forKey: .speedingPlace)
		speedingScore = try values.decodeIfPresent(Double.self, forKey: .speedingScore)
		trips = try values.decodeIfPresent(Int.self, forKey: .trips)
		tripsPlace = try values.decodeIfPresent(Int.self, forKey: .tripsPlace)
		turnPerc = try values.decodeIfPresent(Double.self, forKey: .turnPerc)
		turnPlace = try values.decodeIfPresent(Int.self, forKey: .turnPlace)
		turnScore = try values.decodeIfPresent(Double.self, forKey: .turnScore)
		usersNumber = try values.decodeIfPresent(Int.self, forKey: .usersNumber)
	}

}
