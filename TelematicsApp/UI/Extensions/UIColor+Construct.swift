//
//  UIColor+Construct.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 10/07/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import UIKit

extension UIColor {
    
    public convenience init(alpha: UInt8 = UInt8.max, red: UInt8, green: UInt8, blue: UInt8) {
        let maxValue = CGFloat(UInt8.max)
        self.init(red: CGFloat(red) / maxValue, green: CGFloat(green) / maxValue, blue: CGFloat(blue) / maxValue, alpha: CGFloat(alpha) / maxValue)
    }
    
    public convenience init?(hexString: String) {
        let red, green, blue, alpha: CGFloat
        var hexColor = hexString.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        
        if hexColor.hasPrefix("#") {
            hexColor.remove(at: hexColor.startIndex)
        }
        
        let scanner = Scanner(string: hexColor)
        var hexNumber: UInt64 = 0
        if hexColor.count == 8 {
            if scanner.scanHexInt64(&hexNumber) {
                red = CGFloat((hexNumber & 0xff000000) >> 24) / 255
                green = CGFloat((hexNumber & 0x00ff0000) >> 16) / 255
                blue = CGFloat((hexNumber & 0x0000ff00) >> 8) / 255
                alpha = CGFloat(hexNumber & 0x000000ff) / 255
                
                self.init(red: red, green: green, blue: blue, alpha: alpha)
                return
            }
        } else if hexColor.count == 6 {
            if scanner.scanHexInt64(&hexNumber) {
                red = CGFloat((hexNumber & 0xff0000) >> 16) / 255
                green = CGFloat((hexNumber & 0x00ff00) >> 8) / 255
                blue = CGFloat(hexNumber & 0x0000ff) / 255
                
                self.init(red: red, green: green, blue: blue, alpha: 1)
                return
            }
        }
        
        return nil
    }
    
    public func toHexString(alpha: Bool = false) -> String {
        guard let components = cgColor.components, components.count >= 3 else {
            return ""
        }
        
        let r = Float(components[0])
        let g = Float(components[1])
        let b = Float(components[2])
        var a = Float(1.0)
        
        if components.count >= 4 {
            a = Float(components[3])
        }
        
        if alpha {
            return String(format: "#%02lX%02lX%02lX%02lX", lroundf(r * 255), lroundf(g * 255), lroundf(b * 255), lroundf(a * 255))
        } else {
            return String(format: "#%02lX%02lX%02lX", lroundf(r * 255), lroundf(g * 255), lroundf(b * 255))
        }
        
    }
    
}

extension UIColor {
    typealias RGBA = (red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat)
    var rgb: RGBA {
        var (r, g, b, a): RGBA = (0, 0, 0, 0)
        return getRed(&r, green: &g, blue: &b, alpha: &a) ? (r,g,b,a) : (.zero, .zero, .zero, .zero)
    }
    var r: CGFloat {
        var red: CGFloat = .zero
        return getRed(&red, green: nil, blue: nil, alpha: nil) ? red : .zero
    }
    var g: CGFloat {
        var green: CGFloat = .zero
        return getRed(nil, green: &green, blue: nil, alpha: nil) ? green : .zero
    }
    var b: CGFloat {
        var blue: CGFloat = .zero
        return getRed(nil, green: nil, blue: &blue, alpha: nil) ? blue : .zero
    }
    var a: CGFloat {
        var alpha: CGFloat = .zero
        return getRed(nil, green: nil, blue: nil, alpha: &alpha) ? alpha : .zero
    }
}
