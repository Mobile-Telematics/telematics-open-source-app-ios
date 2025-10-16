//
//  DispatchService.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/07/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation
import UIKit

@objc
class DispatchService: NSObject {
    
    //MARK: - Enums
    @objc
    enum RunloopModesType: Int {
        case commonMode
        case defaultMode
        
        var runloopMode: CFRunLoopMode {
            switch self {
            case .commonMode:
                return CFRunLoopMode.commonModes
            case .defaultMode:
                return CFRunLoopMode.defaultMode
            }
        }
    }
    
    @objc
    enum Runloops: Int {
        case main
        
        var runloop: CFRunLoop {
            switch self {
            case .main:
                return CFRunLoopGetMain()
            }
        }
    }
    
    //MARK: - Properties
    
    @objc
    class func dispatchAsyncOperation(
        onMainQueue completion: @escaping () -> Void
    ) {
        if Thread.isMainThread {
            completion()
        } else {
            DispatchQueue.main.async(execute: completion)
        }
    }
    
    @objc
    class func dispatchForceAsyncOperation(
        onMainQueue completion: @escaping () -> Void
    ) {
        DispatchQueue.main.async(execute: completion)
    }
    
    @objc
    class func dispatchAsyncOperation(
        deadline: TimeInterval,
        onMainQueue completion: @escaping () -> Void
    ) {
        DispatchQueue.main.asyncAfter(
            deadline: .now() + deadline,
            execute: completion
        )
    }
    
    @objc
    class func dispatchAsyncOperation(
        usingMode modeType: RunloopModesType,
        onRunloop runloop: Runloops,
        completion: @escaping () -> Void
    ) {
        if Thread.isMainThread {
            completion()
        } else {
            CFRunLoopPerformBlock(
                runloop.runloop,
                modeType.runloopMode.rawValue,
                completion
            )
        }
    }
    
}
