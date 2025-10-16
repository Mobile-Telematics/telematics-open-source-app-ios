//
//  FloatingSecureTextField.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 08/07/2025.
//  Copyright © 2025 DATA MOTION PTE. LTD. All rights reserved.
//


import UIKit

@IBDesignable
public class FloatingSecureTextField: UITextField {
    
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
    
    public var leftImage: UIImage? = nil {
        didSet {
            self.setupLeftView()
        }
    }
    
    private var _borderColor: UIColor? = nil
    private var errorLabel: UILabel?
    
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
        
        if let errorLabel = errorLabel, errorLabel.superview == nil {
            self.superview?.addSubview(errorLabel)
        }
        
        updateErrorLabelFrame()
    }
    
    public override func textRect(
        forBounds bounds: CGRect
    ) -> CGRect {
        let rect = super.textRect(forBounds: bounds)
        return self.adjustedRect(forBounds: rect)
    }

    public override func editingRect(
        forBounds bounds: CGRect
    ) -> CGRect {
        let rect = super.editingRect(forBounds: bounds)
        return self.adjustedRect(forBounds: rect)
    }
    
    public override func rightViewRect(forBounds bounds: CGRect) -> CGRect {
        CGRect(x: bounds.width - 16 - 24, y: 0, width: 24, height: bounds.height)
    }
    
    public override func leftViewRect(forBounds bounds: CGRect) -> CGRect {
        CGRect(x: 16, y: 0, width: 24, height: bounds.height)
    }
    
    public func setError(_ message: String) {
        layer.borderColor = !message.isEmpty ? UIColor(resource: .errorRed).cgColor : _borderColor?.cgColor
        errorLabel?.text = message
        errorLabel?.isHidden = message.isEmpty
        updateErrorLabelFrame()
    }
    
    public func setError() {
        layer.borderColor = UIColor(resource: .errorRed).cgColor
        updateErrorLabelFrame()
    }
    
    public func removeError() {
        layer.borderColor = self.isFirstResponder ? UIColor(resource: .mainBlack).cgColor : _borderColor?.cgColor
        errorLabel?.isHidden = true
        updateErrorLabelFrame()
    }
    
    // MARK: - Private actions
    private func commonInit() {
        self.borderStyle = .none
        self.addTarget(self, action: #selector(textDidChange), for: .editingChanged)
        self.addTarget(self, action: #selector(becomeResponder), for: .editingDidBegin)
        self.addTarget(self, action: #selector(resignResponder), for: .editingDidEnd)
        
        self.setupErrorLabel()
        self.setupRightView()
        self.setupLeftView()
    }
    
    private func adjustedRect(forBounds bounds: CGRect) -> CGRect {
        let insets = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 8)
        return bounds.inset(by: insets)
    }
    
    private func setupRightView() {
        rightViewMode = .always
        let imageView = UIImageView(
            image: isSecureTextEntry ? .init(resource: .eyeOpened) : .init(resource: .eyeClosed)
        )
        imageView.contentMode = .scaleAspectFit
        rightView = imageView
        rightView?.tintColor = .init(resource: .textDarkGray)
        rightView?.isUserInteractionEnabled = true
        let gesture = UITapGestureRecognizer(
            target: self,
            action: #selector(passwordEyeImageDidTapped)
        )
        rightView?.addGestureRecognizer(gesture)
    }
    
    private func setupLeftView() {
        guard let leftImage else {
            leftViewMode = .never
            return
        }
        
        leftViewMode = .always
        let imageView = UIImageView(
            image: leftImage
        )
        imageView.contentMode = .scaleAspectFit
        leftView = imageView
        leftView?.tintColor = .init(resource: .textDarkGray)
        leftView?.isUserInteractionEnabled = true
        let gesture = UITapGestureRecognizer(target: self, action: #selector(editTextIconDidTapped))
        leftView?.addGestureRecognizer(gesture)
    }
    
    private func setupErrorLabel() {
        let label = UILabel()
        label.textColor = .init(resource: .errorRed)
        label.font = UIFont.systemFont(ofSize: 12)
        label.numberOfLines = 0
        label.isHidden = true
        self.errorLabel = label
    }
    
    private func updateErrorLabelFrame() {
        guard let errorLabel = errorLabel, let _ = self.superview else { return }
        errorLabel.frame = CGRect(
            x: self.frame.origin.x + 16,
            y: self.frame.maxY,
            width: self.frame.width,
            height: 20
        )
    }
    
    @objc private func textDidChange() {
        removeError()
    }
    
    @objc func becomeResponder() {
        removeError()
        layer.borderColor = UIColor(resource: .mainBlack).cgColor
    }

    @objc func resignResponder() {
        layer.borderColor = _borderColor?.cgColor
    }
    
    @objc private func passwordEyeImageDidTapped() {
//        self.becomeFirstResponder()
        isSecureTextEntry.toggle()
        if let eyeImageView = rightView as? UIImageView {
            eyeImageView.image = isSecureTextEntry ? .init(resource: .eyeOpened) : .init(resource: .eyeClosed)
        }
    }
    
    @objc private func editTextIconDidTapped() {
        self.becomeFirstResponder()
    }
}
