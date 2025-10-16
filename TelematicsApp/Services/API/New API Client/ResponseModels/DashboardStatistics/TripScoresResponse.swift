/* 
Copyright (c) 2024 Swift Models Generated from JSON powered by http://www.json4swift.com

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

For support, please feel free to contact me at https://www.linkedin.com/in/syedabsar

*/

import Foundation
public struct TripScoresResponse : Codable {
	let acceleration : Double?
	let braking : Double?
	let cornering : Double?
	let eco : Double?
	let ecoBrakes : Double?
	let ecoDepreciation : Double?
	let ecoFuel : Double?
	let ecoTyres : Double?
	let phoneUsage : Double?
	let safety : Double?
	let speeding : Double?

    public enum CodingKeys: String, CodingKey {

		case acceleration = "Acceleration"
		case braking = "Braking"
		case cornering = "Cornering"
		case eco = "Eco"
		case ecoBrakes = "EcoBrakes"
		case ecoDepreciation = "EcoDepreciation"
		case ecoFuel = "EcoFuel"
		case ecoTyres = "EcoTyres"
		case phoneUsage = "PhoneUsage"
		case safety = "Safety"
		case speeding = "Speeding"
	}

    public init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		acceleration = try values.decodeIfPresent(Double.self, forKey: .acceleration)
		braking = try values.decodeIfPresent(Double.self, forKey: .braking)
		cornering = try values.decodeIfPresent(Double.self, forKey: .cornering)
		eco = try values.decodeIfPresent(Double.self, forKey: .eco)
		ecoBrakes = try values.decodeIfPresent(Double.self, forKey: .ecoBrakes)
		ecoDepreciation = try values.decodeIfPresent(Double.self, forKey: .ecoDepreciation)
		ecoFuel = try values.decodeIfPresent(Double.self, forKey: .ecoFuel)
		ecoTyres = try values.decodeIfPresent(Double.self, forKey: .ecoTyres)
		phoneUsage = try values.decodeIfPresent(Double.self, forKey: .phoneUsage)
		safety = try values.decodeIfPresent(Double.self, forKey: .safety)
		speeding = try values.decodeIfPresent(Double.self, forKey: .speeding)
	}

}
