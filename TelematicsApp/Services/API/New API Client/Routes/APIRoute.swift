//
//  APIRoute.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

public struct APIRoute<T> {
    
    public var routeURL = ""
    public var needAuthorization = false
    public var method = HTTPMethod.get
    public var parameters = [String: Any]()
    public var encoding: ParameterEncoding = JSONEncoding()
    public var decoder: ResponseDecoder<T>
    
    public init(decoder: ResponseDecoder<T>) {
        self.decoder = decoder
    }
    
}
