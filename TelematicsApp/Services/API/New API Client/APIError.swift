//
//  APIError.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 10/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

public enum APIError: Error {
    case noDataInResponse
    case notAuthorized
    case noNetworkConnection
    case invalidDecoder
    case decodingFailed(error: Error)
    case encodingFailed
    case remoteError(error: Error)
    case badRequest
    case remoteError(statusCode: Int, message: String)
    case sessionExpired
    case forbidden
    case unsupportedVersion
    case invalidURL(url: URLConvertible)
    case error(error: Error)
}
