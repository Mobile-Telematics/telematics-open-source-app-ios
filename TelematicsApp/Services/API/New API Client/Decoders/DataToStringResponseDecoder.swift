//
//  DataToStringResponseDecoder.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

public class DataToStringResponseDecoder: ResponseDecoder<String> {
    
    override public func decode(response: HTTPURLResponse, data: Data?) throws -> String {
        guard let data = data else {
            throw APIError.noDataInResponse
        }
        
        guard let string = String(data: data, encoding: .utf8) else {
            throw APIError.invalidDecoder
        }
        
        return string
    }
    
}
