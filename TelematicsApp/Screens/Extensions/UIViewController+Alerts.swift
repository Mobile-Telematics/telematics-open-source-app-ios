//
//  UIViewController+Alerts.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/07/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation
import UIKit
import Dispatch

extension UIViewController {
    
    @objc
    public func presentMessageDialogWithAction(
        title: String,
        message: String,
        image: UIImage? = nil,
        actionTitle: String,
        dismissOnAction: Bool = true,
        action: ((AZDialogViewController) -> Void)? = nil
    ) {
        DispatchService.dispatchAsyncOperation {
            let dialogController = AZDialogViewController(
                title: title,
                message: message,
                verticalSpacing: 16,
                sideSpacing: 48,
                titleFontSize: 24,
                messageFontSize: 16,
                buttonsHeight: 48,
                cancelButtonHeight: 48,
                font: .systemFont(ofSize: 16),
                boldFont: .systemFont(ofSize: 24, weight: .semibold)
            )
            dialogController.titleColor = UIColor(resource: .mainBlack)
            dialogController.messageColor = UIColor(resource: .tintGray)
            dialogController.showSeparator = false
            dialogController.dismissDirection = .none
            dialogController.blurBackground = true
            dialogController.blurEffectStyle = .systemUltraThinMaterialLight
            dialogController.dismissWithOutsideTouch = false
            
            dialogController.imageHandler = { (imageView) in
                if let image {
                    imageView.image = image
                    imageView.contentMode = .scaleAspectFill
                    return true
                } else {
                    return false
                }
            }
            
            dialogController.buttonInit = { index in
                return BorderButton()
            }
            
            dialogController.buttonStyle = { (button, height, position) in
                let color = UIColor(resource: .mainGreen)
                button.setBackgroundImage(
                    UIImage.imageWithColor(UIColor.white),
                    for: []
                )
                button.setTitleColor(
                    color,
                    for: []
                )
                button.layer.masksToBounds = true
                button.layer.borderColor = color.cgColor
                button.layer.cornerRadius = 8
                button.layer.borderWidth = 1
                button.tintColor = color
                button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
            }
            
            let cancelAction = AZDialogAction(title: actionTitle, handler: { dialog in
                self.enableTabBarItems()
                if dismissOnAction {
                    dialog.dismiss()
                }
                if let action = action {
                    DispatchService.dispatchAsyncOperation(
                        deadline: dialogController.animationDuration + 0.05
                    ) {
                        action(dialog)
                    }
                }
            })
            
            dialogController.addAction(cancelAction)
            self.disableTabBarItems()
            dialogController.show(in: self)
        }
    }
    
    @objc
    public func presentMessageDialog(
        title: String,
        message: String,
        image: UIImage? = nil,
        dismissOnAction: Bool = true,
        actionTitle: String,
        action: ((AZDialogViewController) -> Void)? = nil,
        cancelTitle: String,
        cancelAction: ((AZDialogViewController) -> Void)? = nil
    ) {
        DispatchService.dispatchAsyncOperation {
            let dialogController = AZDialogViewController(
                title: title,
                message: message,
                verticalSpacing: 16,
                sideSpacing: 48,
                titleFontSize: 24,
                messageFontSize: 16,
                buttonsHeight: 48,
                cancelButtonHeight: 48,
                font: .systemFont(ofSize: 16),
                boldFont: .systemFont(ofSize: 24, weight: .semibold)
            )
            dialogController.titleColor = UIColor(resource: .mainBlack)
            dialogController.messageColor = UIColor(resource: .tintGray)
            dialogController.showSeparator = false
            dialogController.cancelEnabled = false
            dialogController.dismissDirection = .none
            dialogController.blurBackground = true
            dialogController.blurEffectStyle = .systemUltraThinMaterialLight
            dialogController.dismissWithOutsideTouch = false
            
            dialogController.imageHandler = { (imageView) in
                if let image {
                    imageView.image = image
                    imageView.contentMode = .scaleAspectFill
                    return true
                } else {
                    return false
                }
            }
            
            dialogController.buttonInit = { index in
                return BorderButton()
            }
            
            dialogController.buttonStyle = { (button, height, position) in
                let color = UIColor(resource: .mainGreen)
                button.setBackgroundImage(
                    position == 0 ? UIImage.imageWithColor(color) : UIImage.imageWithColor(.white),
                    for: []
                )
                button.setTitleColor(
                    position == 0 ? .white : color,
                    for: []
                )
                button.layer.masksToBounds = true
                button.layer.borderColor = color.cgColor
                button.layer.cornerRadius = 8
                button.tintColor = position == 0 ? .white : color
                button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
                button.layer.borderWidth = position == 0 ? 0 : 1
            }
            
            let okAction = AZDialogAction(title: actionTitle, handler: { dialog in
                self.enableTabBarItems()
                if dismissOnAction {
                    dialog.dismiss()
                }
                if let action = action {
                    DispatchService.dispatchAsyncOperation(
                        deadline: dialogController.animationDuration + 0.05
                    ) {
                        action(dialog)
                    }
                }
            })
            
            dialogController.addAction(okAction)
            
            let cancelAction = AZDialogAction(title: cancelTitle, handler: { dialog in
                self.enableTabBarItems()
                if dismissOnAction {
                    dialog.dismiss()
                }
                if let cancelAction = cancelAction {
                    DispatchService.dispatchAsyncOperation(
                        deadline: dialogController.animationDuration + 0.05
                    ) {
                        cancelAction(dialog)
                    }
                }
            })
            
            dialogController.addAction(cancelAction)
            self.disableTabBarItems()
            dialogController.show(in: self)
        }
    }
    
    @objc
    public func presentMessageDialogWithTextField(
        title: String?,
        message: String?,
        image: UIImage? = nil,
        textFieldPlaceholder: String?,
        dismissOnAction: Bool = true,
        actionTitle: String,
        action: ((String, AZDialogViewController) -> Void)? = nil,
        cancelTitle: String,
        cancelAction: ((AZDialogViewController) -> Void)? = nil
    ) {
        DispatchService.dispatchAsyncOperation {
            let dialogController = AZDialogViewController(
                title: title,
                message: message,
                verticalSpacing: 16,
                sideSpacing: 48,
                titleFontSize: 24,
                messageFontSize: 16,
                buttonsHeight: 48,
                cancelButtonHeight: 48,
                font: .systemFont(ofSize: 16),
                boldFont: .systemFont(ofSize: 24, weight: .semibold)
            )
            dialogController.titleColor = UIColor(resource: .mainBlack)
            dialogController.messageColor = UIColor(resource: .tintGray)
            dialogController.showSeparator = false
            dialogController.dismissDirection = .none
            dialogController.blurBackground = true
            dialogController.blurEffectStyle = .systemUltraThinMaterialLight
            dialogController.dismissWithOutsideTouch = false
            dialogController.customViewSizeRatio = 0.18
            dialogController.contentOffset = -100

            dialogController.imageHandler = { (imageView) in
                if let image {
                    imageView.image = image
                    imageView.contentMode = .scaleAspectFill
                    return true
                } else {
                    return false
                }
            }

            dialogController.buttonInit = { index in
                let button = BorderButton()
                button.tintColor = .white
                button.backgroundColor = .white
                return button
            }

            dialogController.buttonStyle = { (button, height, position) in
                let color = UIColor(resource: .mainGreen)
                button.setBackgroundImage(
                    UIImage.imageWithColor(UIColor.white),
                    for: []
                )
                button.setTitleColor(
                    color,
                    for: []
                )
                button.layer.masksToBounds = true
                button.layer.borderColor = color.cgColor
                button.layer.cornerRadius = 8
                button.layer.borderWidth = 1
                button.tintColor = color
                button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
            }

            let container = dialogController.container
            let textField = FloatingTextField()
            textField.backgroundColor = UIColor(resource: .mainWhite)
            textField.cornerRadius = 10
            textField.font = .systemFont(ofSize: 14, weight: .regular)
            textField.borderWidth = 1
            textField.borderColor = UIColor(resource: .borderGray)
            textField.textColor = UIColor(resource: .mainBlack)
            textField.tintColor = UIColor(resource: .mainBlack)
            textField.leftInset = 8
            textField.rightInset = 8
            textField.placeholder = textFieldPlaceholder
            textField.returnKeyType = .done
            textField.addTarget(
                dialogController,
                action: #selector(self.textFieldPrimaryActionTriggered(textField:)),
                for: .primaryActionTriggered
            )
            
            container.addSubview(textField)
            textField.snp.makeConstraints {
                $0.left.right.equalToSuperview()
                $0.centerY.equalToSuperview()
                $0.height.equalTo(44)
            }

            let okButton = AZDialogAction(title: actionTitle, handler: { dialog in
                textField.resignFirstResponder()
                if dismissOnAction {
                    dialog.dismiss()
                }
                self.enableTabBarItems()
                if let action = action {
                    DispatchService.dispatchAsyncOperation(
                        deadline: dialogController.animationDuration + 0.05
                    ) {
                        HapticEngineManager.shared.triggerNotificationFeedback(style: .success)
                        action(textField.text ?? "", dialog)
                    }
                }
            })

            dialogController.addAction(okButton)
            
            let cancelButton = AZDialogAction(title: cancelTitle, handler: { dialog in
                textField.resignFirstResponder()
                if dismissOnAction {
                    dialog.dismiss()
                }
                self.enableTabBarItems()
                if let cancelAction = cancelAction {
                    DispatchService.dispatchAsyncOperation(
                        deadline: dialogController.animationDuration + 0.05
                    ) {
                        HapticEngineManager.shared.triggerNotificationFeedback(style: .success)
                        cancelAction(dialog)
                    }
                }
            })

            dialogController.addAction(cancelButton)

            HapticEngineManager.shared.triggerImpactFeedback(style: .soft)
            self.disableTabBarItems()
            dialogController.show(in: self)
        }
    }
    
    // MARK: - Private
    @objc
    private func textFieldPrimaryActionTriggered(
        textField: UITextField
    ) {
        textField.resignFirstResponder()
    }
    
}
