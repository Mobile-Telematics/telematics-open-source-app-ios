//
//  PreferencesService.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 13/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

@objc
public class PreferencesService: NSObject {
    
    // MARK: - Keys
    
    public enum Key: String {
        case dashboardStatistics
        case userDoneWizard
        case isPermissionPopupShown
        case hasRunBefore
        case hasRunBefore220
        case telematicsRecordMode
        case telematicsShiftModeActivated
        case needDistanceInMiles
        case totalDrivenMileageKm
        case totalTracksCount
        
        public var defaultValue: Any? {
            switch self {
            case .dashboardStatistics:
                return nil
            case .userDoneWizard, .isPermissionPopupShown, .hasRunBefore, .hasRunBefore220, .telematicsShiftModeActivated, .needDistanceInMiles:
                return false
            case .telematicsRecordMode:
                return TelematicsRecordMode.alwaysOn.rawValue
            case .totalTracksCount:
                return 0
            case .totalDrivenMileageKm:
                return 0.0
            }
        }
    }
    
    // MARK: - Singleton
    
    @objc
    public static let shared = PreferencesService()
    
    // MARK: - Properties
    
    @objc
    public var telematicsRecordMode: TelematicsRecordMode {
        get {
            let rawValue = value(for: .telematicsRecordMode, ofType: Int.self)
            return TelematicsRecordMode(rawValue: rawValue) ?? .alwaysOn
        }
        set {
            set(newValue.rawValue, forKey: .telematicsRecordMode)
        }
    }
    
    @objc
    public var needDistanceInMiles: Bool {
        get {
            return value(for: .needDistanceInMiles, ofType: Bool.self)
        }
        set {
            set(newValue, forKey: .needDistanceInMiles)
        }
    }
    
    @objc
    public var telematicsShiftModeActivated: Bool {
        get {
            return value(for: .telematicsShiftModeActivated, ofType: Bool.self)
        }
        set {
            set(newValue, forKey: .telematicsShiftModeActivated)
        }
    }
    
    @objc
    public var hasRunBefore: Bool {
        get {
            return value(for: .hasRunBefore, ofType: Bool.self)
        }
        set {
            set(newValue, forKey: .hasRunBefore)
        }
    }
    
    @objc
    public var hasRunBefore220: Bool {
        get {
            return value(for: .hasRunBefore220, ofType: Bool.self)
        }
        set {
            set(newValue, forKey: .hasRunBefore220)
        }
    }
    
    public var isPermissionPopupShown: Bool {
        get {
            return value(for: .isPermissionPopupShown, ofType: Bool.self)
        }
        set {
            set(newValue, forKey: .isPermissionPopupShown)
        }
    }
    
    public var userDoneWizard: Bool {
        get {
            return value(for: .userDoneWizard, ofType: Bool.self)
        }
        set {
            set(newValue, forKey: .userDoneWizard)
        }
    }
    
    public var dashboardStatistics: DashboardStatisticsResponseModel? {
        get {
            return decode(for: DashboardStatisticsResponseModel.self, using: .dashboardStatistics)
        }
        set {
            encode(for: newValue, using: .dashboardStatistics)
        }
    }
    
    @objc
    public func resetDashboardStatistics() {
        self.dashboardStatistics = nil
    }
    
    @objc
    public var totalDrivenMileageKm: Double {
        get {
            return value(for: .totalDrivenMileageKm, ofType: Double.self)
        }
        set {
            set(newValue, forKey: .totalDrivenMileageKm)
        }
    }
    
    @objc
    public var totalTracksCount: Int {
        get {
            return value(for: .totalTracksCount, ofType: Int.self)
        }
        set {
            set(newValue, forKey: .totalTracksCount)
        }
    }
    
    // MARK: - Reset
    public func resetDefaults() {
        UserDefaults.resetStandardUserDefaults()
    }
    
    // MARK: - Constuctor
    
    private override init() {
        super.init()
    }
    
    public func valueOrNil<ValueType>(
        for key: Key,
        ofType type: ValueType.Type
    ) -> ValueType? {
        if let value = UserDefaults.standard.object(forKey: key.rawValue) as? ValueType {
            return value
        }
        if let defaultValue = key.defaultValue as? ValueType {
            return defaultValue
        }
        return nil
    }
    
    public func value<ValueType>(
        for key: Key,
        ofType type: ValueType.Type
    ) -> ValueType {
        return valueOrNil(for: key, ofType: ValueType.self)!
    }
    
    public func set(
        _ value: Any?,
        forKey key: Key
    ) {
        if (value == nil || value is NSNull) {
            UserDefaults.standard.removeObject(forKey: key.rawValue)
            return
        }
        UserDefaults.standard.set(value, forKey: key.rawValue)
        UserDefaults.standard.synchronize()
    }
    
    private func decode<T: Codable>(
        for type: T.Type,
        using key: Key
    ) -> T? {
        guard let data = UserDefaults.standard.object(forKey: key.rawValue) as? Data else {
            return nil
        }
        let decodedObject = try? JSONDecoder().decode(type, from: data)
        return decodedObject
    }

    private func encode<T: Codable>(
        for type: T,
        using key: Key
    ) {
        let encodedData = try? JSONEncoder().encode(type)
        UserDefaults.standard.set(encodedData, forKey: key.rawValue)
        UserDefaults.standard.synchronize()
    }
    
}
