//
//  FloatingSearchTextField.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/07/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import UIKit

@IBDesignable
public class FloatingSearchTextField: UITextField {
    
    @IBInspectable var borderWidth: CGFloat = 0 {
        didSet {
            layer.borderWidth = borderWidth
        }
    }
    
    @IBInspectable var borderColor: UIColor? {
        didSet {
            layer.borderColor = borderColor?.cgColor
            _borderColor = borderColor
        }
    }
    
    @IBInspectable var cornerRadius: CGFloat = 0 {
        didSet {
            layer.cornerRadius = cornerRadius
            layer.masksToBounds = cornerRadius > 0
        }
    }
    
    @IBInspectable var topInset: CGFloat = 0
    @IBInspectable var bottomInset: CGFloat = 0
    @IBInspectable var leftInset: CGFloat = 0
    @IBInspectable var rightInset: CGFloat = 0
    
    private var _borderColor: UIColor? = nil
    
    // MARK: - Override methods
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required public init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }
    
    public override func layoutSubviews() {
        super.layoutSubviews()
        
    }
    
    public override func textRect(
        forBounds bounds: CGRect
    ) -> CGRect {
        let rect = super.textRect(
            forBounds: bounds
        )
        let insets = UIEdgeInsets(
            top: topInset,
            left: leftInset,
            bottom: bottomInset,
            right: rightInset
        )
        return rect.inset(
            by: insets
        )
    }

    public override func editingRect(
        forBounds bounds: CGRect
    ) -> CGRect {
        let rect = super.editingRect(
            forBounds: bounds
        )
        let insets = UIEdgeInsets(
            top: topInset,
            left: leftInset,
            bottom: bottomInset,
            right: rightInset
        )
        return rect.inset(
            by: insets
        )
    }
    
    public override func leftViewRect(
        forBounds bounds: CGRect
    ) -> CGRect {
        return CGRect(
            x: 16,
            y: 0,
            width: 24,
            height: bounds.height
        )
    }
    
    
    // MARK: - Private actions
    private func commonInit() {
        self.borderStyle = .none
        self.addTarget(
            self,
            action: #selector(becomeResponder),
            for: .editingDidBegin
        )
        self.addTarget(
            self,
            action: #selector(resignResponder),
            for: .editingDidEnd
        )
        
        self.buildAppearancedTextField()
    }
    
    private func buildAppearancedTextField() {
        rightView?.tintColor = UIColor(resource: .tintGray)
        rightView?.isUserInteractionEnabled = true
        let gesture = UITapGestureRecognizer(
            target: self,
            action: #selector(editTextIconDidTapped)
        )
        rightView?.addGestureRecognizer(gesture)
    }
    
    @objc func becomeResponder() {
        self.layer.borderColor = UIColor(resource: .tintGray).cgColor
    }

    @objc func resignResponder() {
        self.layer.borderColor = _borderColor?.cgColor
    }
    
    @objc private func editTextIconDidTapped() {
        self.becomeFirstResponder()
    }
}
