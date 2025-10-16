//
//  Request+Headers.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 10/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

extension URLRequest {
    
    private enum Header: String {
        case authorization = "Authorization"
        case acceptLanguage = "Accept-Language"
        case accept = "Accept"
        case contentType = "Content-Type"
        case secret = "secret"
        case providerid = "providerid"
        case producttype = "producttype"
        case agent = "User-Agent"
        case clientPlatform = "ClientPlatform"
        case clientVersion = "ClientVersion"
    }
        
    public mutating func setContentType(_ type: String) {
        setValue(type, forHTTPHeaderField: Header.contentType.rawValue)
    }
    
    public mutating func setAcceptType(_ type: String) {
        setValue(type, forHTTPHeaderField: Header.accept.rawValue)
    }
    
    public mutating func setAuthorizationToken(_ token: String) {
        setValue("Bearer \(token)", forHTTPHeaderField: Header.authorization.rawValue)
    }
    
    public mutating func setLanguage(_ language: String) {
        setValue(language, forHTTPHeaderField: Header.acceptLanguage.rawValue)
    }
    
    public mutating func setSecret(_ secret: String) {
        setValue(secret, forHTTPHeaderField: Header.secret.rawValue)
    }
    
    public mutating func setProviderid(_ providerid: String) {
        setValue(providerid, forHTTPHeaderField: Header.providerid.rawValue)
    }
    
    public mutating func setProductType(_ productType: String) {
        setValue(productType, forHTTPHeaderField: Header.producttype.rawValue)
    }
    
    public mutating func setAgent(_ agent: String) {
        setValue(agent, forHTTPHeaderField: Header.agent.rawValue)
    }
    
    public mutating func setClientPlatform(_ platform: String) {
        setValue(platform, forHTTPHeaderField: Header.clientPlatform.rawValue)
    }
    
    public mutating func setClientVersion(_ version: String) {
        setValue(version, forHTTPHeaderField: Header.clientVersion.rawValue)
    }
}
