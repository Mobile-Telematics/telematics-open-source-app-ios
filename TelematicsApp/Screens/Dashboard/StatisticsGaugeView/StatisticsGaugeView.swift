//
//  BreakdownView.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 22.10.21.
//  Copyright © 2021 Qulix Systems. All rights reserved.
//

import UIKit

class StatisticsGaugeView: UIView {
    
    @IBOutlet weak var contentView: UIView!
    @IBOutlet weak var scoreProgressContainer: UIView!
    @IBOutlet weak var scoreCountingLabel: UILabel!
    
    private var backgroundScoreLayer: CAShapeLayer?
    private var progressScoreLayer: CAShapeLayer?
    private var counterScoreStartValue = 0
    private var counterScoreEndValue = 0
    private var counterScoreDuration: TimeInterval = 0
    private var counterScoreDisplayLink: CADisplayLink?
    private var counterScoreStartDate: Date?
        
    var duration: TimeInterval = 1.0 {
        didSet {
            setNeedsLayout()
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("StatisticsGaugeView", owner: self, options: nil)
        addSubview(contentView)
        contentView.frame = self.bounds
        contentView.autoresizingMask = [.flexibleWidth,.flexibleHeight]
        
        let backgroundScoreLayer = configureBackgroundScoreLayer()
        scoreProgressContainer.layer.insertSublayer(backgroundScoreLayer, at: 0)
        self.backgroundScoreLayer = backgroundScoreLayer
        
        let progressScoreLayer = configureScoreProgressLayer()
        scoreProgressContainer.layer.insertSublayer(progressScoreLayer, above: backgroundScoreLayer)
        self.progressScoreLayer = progressScoreLayer
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        self.backgroundScoreLayer?.path = configureScoreProgressBarPath()
        self.progressScoreLayer?.path = configureScoreProgressBarPath()
    }
    
    public func configureDemoMode() {
        resetScoreProgressBar()
        self.progressScoreLayer?.strokeEnd = 1
        self.progressScoreLayer?.strokeColor = UIColor(resource: .backgroundLightGray).cgColor
        self.scoreCountingLabel.textColor = UIColor(resource: .textGray)
        self.scoreCountingLabel.text = "N/A"
        self.scoreCountingLabel.font = .systemFont(ofSize: 24, weight: .medium)
    }
    
    public func startScoreAnimation(for result: Double) {
        resetScoreProgressBar()
        let end = result / 100
        self.progressScoreLayer?.strokeEnd = CGFloat(end)
        
        let strokeEndAnimation = CABasicAnimation(keyPath: "strokeEnd")
        strokeEndAnimation.fromValue = 0
        strokeEndAnimation.toValue = end
        strokeEndAnimation.duration = duration
        self.progressScoreLayer?.add(strokeEndAnimation, forKey: "strokeEndAnimation")
        
//        let intermetiateColors = ColorsHelper().getIntermediateColors(forProgress: 100)
//        self.progressScoreLayer?.strokeColor = intermetiateColors.last
//
//        let strokeColorAnimation = CAKeyframeAnimation(keyPath: "strokeColor")
//        strokeColorAnimation.values = intermetiateColors
//        strokeColorAnimation.duration = duration
//        self.progressScoreLayer?.add(strokeColorAnimation, forKey: "strokeColorAnimation")
//        self.progressScoreLayer?.strokeColor = Appearance.shared.greenColor.cgColor
        
        let color = self.getColor(percentage: result)
        self.scoreCountingLabel.font = .systemFont(ofSize: 44, weight: .bold)
        self.scoreCountingLabel.textColor = color
        self.progressScoreLayer?.strokeColor = color.cgColor
        self.backgroundScoreLayer?.strokeColor = color.withAlphaComponent(0.3).cgColor
        
        self.counterScoreDuration = duration
        self.counterScoreStartValue = 0
        self.counterScoreEndValue = Int(result)
        
        let displayLink = CADisplayLink(target: self, selector: #selector(handleCounterScoreUpdate))
        displayLink.add(to: .main, forMode: .common)
        self.counterScoreDisplayLink = displayLink
        self.counterScoreStartDate = Date()
    }
        
    //MARK: - Private methods
    private func getColor(percentage: Double) -> UIColor {
        switch percentage {
        case 0...55:
            return UIColor(resource: .mainRed)
        case 56...70:
            return UIColor(resource: .mainOrange)
        case 71...85:
            return UIColor(resource: .mainYellow)
        case 85...100:
            return UIColor(resource: .secondaryGreen)
        default:
            return UIColor(resource: .secondaryGreen)
        }
    }
    
    private func configureBackgroundScoreLayer() -> CAShapeLayer {
        
        let backgroundLayer = CAShapeLayer()
        backgroundLayer.path = configureScoreProgressBarPath()
        backgroundLayer.strokeColor = UIColor(resource: .backgroundLightGray).cgColor
        backgroundLayer.lineWidth = 10.0
        backgroundLayer.lineCap = .round
        backgroundLayer.fillColor = UIColor.white.cgColor
        
        return backgroundLayer
    }
    
    private func configureScoreProgressLayer() -> CAShapeLayer {
        
        let progressLayer = CAShapeLayer()
        progressLayer.path = configureScoreProgressBarPath()
        progressLayer.strokeColor = nil
        progressLayer.lineWidth = 10.0
        progressLayer.lineCap = .round
        progressLayer.fillColor = nil
        progressLayer.strokeEnd = 0
        
        return progressLayer
    }
    
    private func configureScoreProgressBarPath() -> CGPath {
        UIBezierPath(
            arcCenter: self.scoreProgressContainer.bounds.bottomCenter,
            radius: self.scoreProgressContainer.frame.width / 2,
            startAngle:  CGFloat.pi,
            endAngle: 2 * CGFloat.pi,
            clockwise: true
        ).cgPath
    }
    
    private func resetScoreProgressBar() {
        self.progressScoreLayer?.strokeEnd = 0
        self.progressScoreLayer?.strokeColor = nil
        self.progressScoreLayer?.removeAllAnimations()
        
        self.counterScoreDisplayLink?.invalidate()
        self.counterScoreDisplayLink = nil
        
        self.counterScoreStartDate = nil
        
        self.scoreCountingLabel.text = "0"
    }
    
    @objc private func handleCounterScoreUpdate() {
        guard let startDate = self.counterScoreStartDate else {
            return
        }
        
        let elapsedTime = Date().timeIntervalSince(startDate)
        guard elapsedTime < self.counterScoreDuration else {
            self.counterScoreDisplayLink?.invalidate()
            self.counterScoreDisplayLink = nil
            self.counterScoreStartDate = nil
            self.scoreCountingLabel.text = "\(counterScoreEndValue)"
            return
        }
        
        let percentage = elapsedTime / self.counterScoreDuration
        let value = Double(self.counterScoreStartValue) + percentage * Double(self.counterScoreEndValue - self.counterScoreStartValue)
        let result = Int(value.rounded())
        self.scoreCountingLabel.text = "\(result)"
        
    }
    
}
