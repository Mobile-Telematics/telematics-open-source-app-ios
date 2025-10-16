//
//  Double+DistanceConverter.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 13/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

extension Double {
    
    func convert(
        from originalUnit: UnitLength,
        to convertedUnit: UnitLength
    ) -> Double {
        Measurement(
            value: self,
            unit: originalUnit
        ).converted(
            to: convertedUnit
        ).value
    }
    
    func convertMeasurement(
        from originalUnit: UnitLength,
        to convertedUnit: UnitLength,
        maximumFractionDigits: Int
    ) -> String {
        let numberFormatter = NumberFormatter()
        numberFormatter.maximumFractionDigits = maximumFractionDigits
        let formatter = MeasurementFormatter()
        formatter.numberFormatter = numberFormatter
        formatter.unitStyle = .long
        formatter.unitOptions = .providedUnit
        let measurement = Measurement(
            value: self,
            unit: originalUnit
        ).converted(to: convertedUnit)
        
        return formatter.string(from: measurement)
    }
    
    func rounded(toPlaces places:Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
    
    func roundToDecimal(_ fractionDigits: Int) -> Double {
        let multiplier = pow(10, Double(fractionDigits))
        return Darwin.round(self * multiplier) / multiplier
    }
    
    func minutesToHours() -> Double {
        return self / 60
    }
    
}
