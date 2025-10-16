/* 
Copyright (c) 2024 Swift Models Generated from JSON powered by http://www.json4swift.com

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

For support, please feel free to contact me at https://www.linkedin.com/in/syedabsar

*/

import Foundation
public struct TransportType : Codable {
	let confirmNeeded : Bool?
	let current : String?
	let isChanged : Bool?

	enum CodingKeys: String, CodingKey {

		case confirmNeeded = "ConfirmNeeded"
		case current = "Current"
		case isChanged = "IsChanged"
	}
    
    func getOriginCodeImage() -> UIImage {
        guard let current else {
            return UIImage(resource: .driverGreen)
        }
        
        switch current {
        case "OriginalDriver":
            return UIImage(resource: .driverGreen)
        case "Passenger", "Passanger":
            return UIImage(resource: .passengerGreen)
        case "Bus":
            return UIImage(resource: .busGreen)
        case "Motorcycle":
            return UIImage(resource: .motorcycleGreen)
        case "Train":
            return UIImage(resource: .trainGreen)
        case "Taxi":
            return UIImage(resource: .taxiGreen)
        case "Bicycle":
            return UIImage(resource: .bicycleGreen)
        case "Other":
            return UIImage(resource: .otherGreen)
        default:
            return UIImage(resource: .driverGreen)
        }
    }
    
    func getOriginCodeText() -> String {
        guard let current else {
            return "Driver"
        }
        switch current {
        case "OriginalDriver":
            return "Driver"
        case "Passenger", "Passanger":
            return "Passenger"
        case "Bus":
            return "Bus"
        case "Motorcycle":
            return "Motorcycle"
        case "Train":
            return "Train"
        case "Taxi":
            return "Taxi"
        case "Bicycle":
            return "Bicycle"
        case "Other":
            return "Other"
        default:
            return "Driver"
        }
    }

    public init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		confirmNeeded = try values.decodeIfPresent(Bool.self, forKey: .confirmNeeded)
		current = try values.decodeIfPresent(String.self, forKey: .current)
		isChanged = try values.decodeIfPresent(Bool.self, forKey: .isChanged)
	}

}
