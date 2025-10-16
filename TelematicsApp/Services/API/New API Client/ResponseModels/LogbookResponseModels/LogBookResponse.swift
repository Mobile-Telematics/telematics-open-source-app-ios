//
//  LogbookResponse.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 29/05/2025.
//  Copyright © 2025 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

public struct LogBookResponse: Codable {
    let success: Bool
    let statusCode: Int
    let message: String?
    let result: LogBookResult?

    enum CodingKeys: String, CodingKey {
        case success = "success"
        case statusCode = "status_code"
        case message = "message"
        case result = "result"
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        success = try values.decode(Bool.self, forKey: .success)
        statusCode = try values.decode(Int.self, forKey: .statusCode)
        message = try values.decodeIfPresent(String.self, forKey: .message)
        result = try values.decodeIfPresent(LogBookResult.self, forKey: .result)
    }

}

public struct LogBookResult: Codable {
    let email: String?
    let status: String?
    let message: String?
    let requestId: String?

    enum CodingKeys: String, CodingKey {
        case email = "email"
        case status = "status"
        case message = "message"
        case requestId = "request_id"
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        email = try values.decodeIfPresent(String.self, forKey: .email)
        status = try values.decodeIfPresent(String.self, forKey: .status)
        message = try values.decodeIfPresent(String.self, forKey: .message)
        requestId = try values.decodeIfPresent(String.self, forKey: .requestId)
    }
}
