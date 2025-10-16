//
//  HapticEngineManager.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 10/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation
import UIKit
import AVFoundation

public class HapticEngineManager: NSObject {
    
    public enum ImpactFeedbackStyle {
        case light
        case medium
        case heavy
        case rigid
        case soft
        
        var value: UIImpactFeedbackGenerator.FeedbackStyle {
            switch self {
            case .light:
                return .light
            case .medium:
                return .medium
            case .heavy:
                return .heavy
            case .rigid:
                return .rigid
            case .soft:
                return .soft
            }
        }
    }
    
    public enum NotificationFeedbackStyle {
        case success
        case warning
        case error
        
        var value: UINotificationFeedbackGenerator.FeedbackType {
            switch self {
            case .success:
                return .success
            case .warning:
                return .warning
            case .error:
                return .error
            }
        }
    }
    
    // MARK: - Singleton
    public static let shared = HapticEngineManager()
    
    private override init() {
        super.init()
        
    }
    
    public func triggerImpactFeedback(style: ImpactFeedbackStyle) {
        DispatchService.dispatchAsyncOperation {
            let impactFeedbackGenerator = UIImpactFeedbackGenerator(style: style.value)
            impactFeedbackGenerator.prepare()
            impactFeedbackGenerator.impactOccurred()
        }
    }
    
    public func triggerSelectionFeedback() {
        DispatchService.dispatchAsyncOperation {
            let selectionFeedbackGenerator = UISelectionFeedbackGenerator()
            selectionFeedbackGenerator.prepare()
            selectionFeedbackGenerator.selectionChanged()
        }
    }
    
    public func triggerNotificationFeedback(style: NotificationFeedbackStyle) {
        DispatchService.dispatchAsyncOperation {
            let notificationFeedbackGenerator = UINotificationFeedbackGenerator()
            notificationFeedbackGenerator.prepare()
            notificationFeedbackGenerator.notificationOccurred(style.value)
        }
    }
    
}
