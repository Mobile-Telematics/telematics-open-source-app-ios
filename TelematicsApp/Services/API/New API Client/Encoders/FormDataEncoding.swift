//
//  FormDataEncoding.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

public class FormDataEncoding: ParameterEncoding {
    
    // MARK: - Properties
    
    private let urlEncoding = URLEncoding(destination: .httpBody)
    
    // MARK: - Encoding
    
    public func encode(_ urlRequest: URLRequestConvertible, with parameters: Parameters?) throws -> URLRequest {
        var request = try urlEncoding.encode(urlRequest, with: parameters)
        request.setValue("text; charset=utf-8", forHTTPHeaderField: "Content-Type")
        return request
    }
    
}
