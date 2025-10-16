//
//  LogBookResponseDecoder.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 29/05/2025.
//  Copyright © 2025 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

class LogBookResponseDecoder: ResponseDecoder<LogBookResponse> {
    
    override func decode(response: HTTPURLResponse, data: Data?) throws -> LogBookResponse {
        guard let data = data else {
            throw APIError.noDataInResponse
        }
        
        let decoder = JSONDecoder()
        return try decoder.decode(LogBookResponse.self, from: data)
    }
    
}
