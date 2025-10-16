//
//  UnsupportedVersionViewController.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 08/07/2025.
//  Copyright © 2025 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation
import UIKit

public class UnsupportedVersionViewController: UIViewController {
    
    // MARK: - Properties
    
    @IBOutlet weak var titleLabel: CustomLabel!
    @IBOutlet weak var detailsLabel: CustomLabel!
    @IBOutlet weak var updateButton: CustomButton!
    
    
    // MARK: - Outlets
    
    
    // MARK: - Life Cycle
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        self.configureUI()
    }
    

    
    // MARK: - Actions
    
    @IBAction func updateButtonTapped(_ sender: Any) {
        UIApplication.shared.openAppStore()
    }
    
    
    // MARK: - Private
    
    private func configureUI() {
        self.titleLabel.text = localizeString("UnsupportedVersionErrorTitle")
        self.detailsLabel.text = localizeString("UnsupportedVersionErrorDesc")
        self.updateButton.setTitle(localizeString("Update"), for: [])
    }
    
}
