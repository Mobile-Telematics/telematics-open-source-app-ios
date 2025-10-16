//
//  AuthTokenReceiver.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 10/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

public protocol AuthTokenReceiver: NSObjectProtocol {
    func receive() -> AuthToken?
}

public struct AuthToken {
    let jwtToken: String
    let refreshToken: String
}
