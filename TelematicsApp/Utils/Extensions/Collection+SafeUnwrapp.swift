//
//  Collection+SafeUnwrapp.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 10/07/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

extension Collection {
    subscript (safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}
