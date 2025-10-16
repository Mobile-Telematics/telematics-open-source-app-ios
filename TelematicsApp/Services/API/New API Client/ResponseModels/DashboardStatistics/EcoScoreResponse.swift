/* 
Copyright (c) 2024 Swift Models Generated from JSON powered by http://www.json4swift.com

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

For support, please feel free to contact me at https://www.linkedin.com/in/syedabsar

*/

import Foundation
public struct EcoScoreResponse : Codable {
	let appId : String?
	let companyId : String?
	let ecoScore : Double?
	let ecoScoreBrakes : Double?
	let ecoScoreDepreciation : Double?
	let ecoScoreFuel : Double?
	let ecoScoreTyres : Double?
	let instanceId : String?
	let permissionsLevel : Int?
	let trustLevel : Double?
	let userId : String?

	enum CodingKeys: String, CodingKey {

		case appId = "AppId"
		case companyId = "CompanyId"
		case ecoScore = "EcoScore"
		case ecoScoreBrakes = "EcoScoreBrakes"
		case ecoScoreDepreciation = "EcoScoreDepreciation"
		case ecoScoreFuel = "EcoScoreFuel"
		case ecoScoreTyres = "EcoScoreTyres"
		case instanceId = "InstanceId"
		case permissionsLevel = "PermissionsLevel"
		case trustLevel = "TrustLevel"
		case userId = "UserId"
	}

    public init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		appId = try values.decodeIfPresent(String.self, forKey: .appId)
		companyId = try values.decodeIfPresent(String.self, forKey: .companyId)
		ecoScore = try values.decodeIfPresent(Double.self, forKey: .ecoScore)
		ecoScoreBrakes = try values.decodeIfPresent(Double.self, forKey: .ecoScoreBrakes)
		ecoScoreDepreciation = try values.decodeIfPresent(Double.self, forKey: .ecoScoreDepreciation)
		ecoScoreFuel = try values.decodeIfPresent(Double.self, forKey: .ecoScoreFuel)
		ecoScoreTyres = try values.decodeIfPresent(Double.self, forKey: .ecoScoreTyres)
		instanceId = try values.decodeIfPresent(String.self, forKey: .instanceId)
		permissionsLevel = try values.decodeIfPresent(Int.self, forKey: .permissionsLevel)
		trustLevel = try values.decodeIfPresent(Double.self, forKey: .trustLevel)
		userId = try values.decodeIfPresent(String.self, forKey: .userId)
	}

}
