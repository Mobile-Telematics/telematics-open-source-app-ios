//
//  RecordModeViewController.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 17/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation
import UIKit
import TelematicsSDK

protocol RecordModeViewControllerDelegate: NSObjectProtocol {
    func okButtonTapped()
    func cancelButtonTapped()
}

class RecordModeViewController: UIViewController {
    
    // MARK: - Properties
    
    private var currentRecordMode: TelematicsRecordMode = .alwaysOn
    private var selectedRecordMode: TelematicsRecordMode = .alwaysOn
    
    // MARK: - Delegate
    
    weak var delegate: RecordModeViewControllerDelegate?
    
    // MARK: - Outlets
    
    @IBOutlet weak var alwaysOnOptionStack: UIStackView!
    @IBOutlet weak var shiftModeOptionStack: UIStackView!
    @IBOutlet weak var onDemandOptionStack: UIStackView!
    @IBOutlet weak var disabledOptionStack: UIStackView!
    
    @IBOutlet weak var alwaysOnImageView: UIImageView!
    @IBOutlet weak var shiftModeImageView: UIImageView!
    @IBOutlet weak var onDemandImageView: UIImageView!
    @IBOutlet weak var disabledImageView: UIImageView!
    @IBOutlet weak var okButton: BorderButton!
    
    // MARK: - Life Cycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.configureGestures()
        self.configureUI()
    }
    
    // MARK: - Actions
    
    @IBAction func okButtonTapped(_ sender: Any) {
        HapticEngineManager.shared.triggerImpactFeedback(style: .soft)
        self.setupTelematicsSDK()
    }
    
    @IBAction func cancelButtonTapped(_ sender: Any) {
        HapticEngineManager.shared.triggerImpactFeedback(style: .soft)
        self.delegate?.cancelButtonTapped()
        self.dismiss(animated: true)
    }
    
    // MARK: - Pubblic Methods
    
    func setCurrentRecordMode(recordMode: TelematicsRecordMode) {
        currentRecordMode = recordMode
        selectedRecordMode = recordMode
    }
    
    // MARK: - Private func
    private func configureUI() {
        self.alwaysOnImageView.image = selectedRecordMode == .alwaysOn ? UIImage(resource: .businessTagSelected) : UIImage(resource: .businessTagNotSelected)
        self.shiftModeImageView.image = selectedRecordMode == .shiftMode ? UIImage(resource: .businessTagSelected) : UIImage(resource: .businessTagNotSelected)
        self.onDemandImageView.image = selectedRecordMode == .onDemand ? UIImage(resource: .businessTagSelected) : UIImage(resource: .businessTagNotSelected)
        self.disabledImageView.image = selectedRecordMode == .disabled ? UIImage(resource: .businessTagSelected) : UIImage(resource: .businessTagNotSelected)
        
        if selectedRecordMode == currentRecordMode {
            self.okButton.disable()
        } else {
            self.okButton.enable()
        }
    }
    
    private func configureGestures() {
        let alwaysOnGesture = UITapGestureRecognizer(target: self, action: #selector(alwaysOnOptionTapped))
        self.alwaysOnOptionStack.addGestureRecognizer(alwaysOnGesture)
        
        let shiftModeGesture = UITapGestureRecognizer(target: self, action: #selector(shiftModeOptionTapped))
        self.shiftModeOptionStack.addGestureRecognizer(shiftModeGesture)
        
        let onDemandGesture = UITapGestureRecognizer(target: self, action: #selector(onDemandOptionTapped))
        self.onDemandOptionStack.addGestureRecognizer(onDemandGesture)
        
        let disabledGesture = UITapGestureRecognizer(target: self, action: #selector(disabledOptionTapped))
        self.disabledOptionStack.addGestureRecognizer(disabledGesture)
    }
    
    @objc
    private func alwaysOnOptionTapped() {
        self.selectedRecordMode = .alwaysOn
        self.configureUI()
    }
    
    @objc
    private func shiftModeOptionTapped() {
        self.selectedRecordMode = .shiftMode
        self.configureUI()
    }
    
    @objc
    private func onDemandOptionTapped() {
        self.selectedRecordMode = .onDemand
        self.configureUI()
    }
    
    @objc
    private func disabledOptionTapped() {
        self.selectedRecordMode = .disabled
        self.configureUI()
    }
    
    private func setupTelematicsSDK() {
        PreferencesService.shared.telematicsRecordMode = self.selectedRecordMode
        PreferencesService.shared.telematicsShiftModeActivated = false
        
        if RPEntry.instance.isTracking() {
            RPEntry.instance.stopTracking()
        }
        
        switch selectedRecordMode {
        case .disabled:
            RPEntry.instance.setDisableTracking(disableTracking: true)
            RPEntry.instance.setEnableSdk(false)
        case .shiftMode:
            RPEntry.instance.setEnableSdk(false)
            RPEntry.instance.setDisableTracking(disableTracking: true)
        case .onDemand:
            RPEntry.instance.setEnableSdk(true)
            RPEntry.instance.setDisableTracking(disableTracking: true)
        case .alwaysOn:
            RPEntry.instance.setEnableSdk(true)
            RPEntry.instance.setDisableTracking(disableTracking: false)
        }
        
        self.dismiss(animated: true) { [weak self] in
            self?.delegate?.okButtonTapped()
        }
    }
}
