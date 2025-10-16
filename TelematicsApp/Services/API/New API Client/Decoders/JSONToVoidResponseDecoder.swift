//
//  JSONToVoidResponseDecoder.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

public class JSONToVoidResponseDecoder: ResponseDecoder<Void> {
    
    public override func decode(response: HTTPURLResponse, data: Data?) throws -> Void {
        
    }
}
