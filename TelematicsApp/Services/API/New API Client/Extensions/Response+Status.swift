//
//  Response+Status.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 10/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

extension HTTPURLResponse {
    
    public var isSuccessful: Bool {
        let range = 200..<300
        return range ~= statusCode
    }
    
    public var isServerError: Bool {
        let range = 500..<600
        return range ~= statusCode
    }
    
    public var unauthorized: Bool {
        return statusCode == 401
    }
    
    public var isBadRequest: Bool {
        return statusCode == 400
    }
    
    public var forbidden: Bool {
        return statusCode == 403
    }
    
    public var unsupportedVersion: Bool {
        statusCode == 410
    }
    
    public var statusString: String {
        HTTPURLResponse.localizedString(forStatusCode: self.statusCode)
    }
    
}
