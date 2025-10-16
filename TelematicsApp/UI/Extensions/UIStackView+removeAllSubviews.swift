//
//  UIStackView+removeAllSubviews.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 24/09/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import UIKit

extension UIStackView {

    func removeAllArrangedSubviews() {

        let removedSubviews = arrangedSubviews.reduce([]) { (allSubviews, subview) -> [UIView] in
            self.removeArrangedSubview(subview)
            return allSubviews + [subview]
        }

        NSLayoutConstraint.deactivate(removedSubviews.flatMap{ $0.constraints })
        removedSubviews.forEach { $0.removeFromSuperview() }
    }
}
