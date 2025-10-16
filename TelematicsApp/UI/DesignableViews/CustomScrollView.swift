//
//  CustomScrollView.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/07/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import UIKit

public class CustomScrollView: UIScrollView {
    
    // MARK: - Initializers
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        
        initScrollView()
    }
    
    public required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        
        initScrollView()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(
            self,
            name: UIResponder.keyboardDidShowNotification,
            object: nil
        )
        NotificationCenter.default.removeObserver(
            self,
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }
    
    // MARK: - UI Initialization
    
    private func initScrollView() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.keyboardDidShow),
            name: UIResponder.keyboardDidShowNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.keyboardDidHide),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }
    
    // MARK: - Handlers
    @objc func keyboardDidShow(
        notification: NSNotification
    ) {
        let keyboardHeight = notification.keyboardSize.height
        self.contentInset = UIEdgeInsets(.bottom(value: keyboardHeight))
        self.scrollIndicatorInsets = UIEdgeInsets(.bottom(value: keyboardHeight))
    }
    
    @objc func keyboardDidHide(
        notification: NSNotification
    ) {
        self.contentInset = .zero
        self.scrollIndicatorInsets = .zero
    }
}
