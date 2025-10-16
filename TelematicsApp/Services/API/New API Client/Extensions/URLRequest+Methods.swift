//
//  URLRequest+Methods.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 10/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

extension URLRequest {
    /// Returns the `httpMethod` as Alamofire's `HTTPMethod` type.
    public var method: HTTPMethod? {
        get { httpMethod.flatMap(HTTPMethod.init) }
        set { httpMethod = newValue?.rawValue }
    }
    
}
