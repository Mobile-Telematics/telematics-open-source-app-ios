//
//  RequestParametersConvertible.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 29/05/2025.
//  Copyright © 2025 DATA MOTION PTE. LTD. All rights reserved.
//


import Foundation

protocol RequestParametersConvertible {
    func asParameters() -> [String: Any]
}
