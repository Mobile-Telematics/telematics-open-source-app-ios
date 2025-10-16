//
//  TripBreakdownView.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 3.05.23.
//  Copyright © 2023 Qulix Systems. All rights reserved.
//

import UIKit

enum EcoScoreType {
    case fuel, tires, brakes, costOfOwnership
    
    var image: UIImage {
        switch self {
        case .fuel:
            return UIImage(resource: .icFuel)
        case .tires:
            return UIImage(resource: .icTyres)
        case .brakes:
            return UIImage(resource: .icBrakes)
        case .costOfOwnership:
            return UIImage(resource: .icCarValue)
        }
    }
    
    var text: String {
        switch self {
        case .fuel:
            return "Fuel"
        case .tires:
            return "Tires"
        case .brakes:
            return "Brakes"
        case .costOfOwnership:
            return "Cost of ownership"
        }
    }
    
}

class EcoScoreView: UIView {
    
    @IBOutlet var contentView: UIView!
    @IBOutlet weak var typeImageView: UIImageView!
    @IBOutlet weak var typeLabel: UILabel!
    @IBOutlet weak var rateProgressView: UIProgressView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
    }
    
    func configure(
        type: EcoScoreType,
        percentages: Double
    ) {
        typeImageView.image = type.image
        typeLabel.text = type.text
        rateProgressView.progress = Float(percentages / 100)
        rateProgressView.progressTintColor = self.getColor(percentage: percentages)
    }
    
    private func getColor(percentage: Double) -> UIColor {
        if percentage > 80 {
            return UIColor(resource: .secondaryGreen)
        } else if percentage > 60 {
            return UIColor(resource: .mainYellow)
        } else if percentage > 40 {
            return UIColor(resource: .mainOrange)
        }
        return UIColor(resource: .mainRed)
    }
    
    // MARK: - Private
    private func commonInit() {
        Bundle.main.loadNibNamed("EcoScoreView", owner: self, options: nil)
        addSubview(contentView)
        contentView.frame = self.bounds
        contentView.autoresizingMask = [.flexibleWidth,.flexibleHeight]
    }

}
