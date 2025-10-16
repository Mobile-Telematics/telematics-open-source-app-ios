//
//  ExpiredSessionViewController.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 08/07/2025.
//  Copyright © 2025 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation
import UIKit

public class ExpiredSessionViewController: UIViewController {
    
    // MARK: - Outlets
    
    @IBOutlet weak var titleLabel: CustomLabel!
    @IBOutlet weak var detailsLabel: CustomLabel!
    @IBOutlet weak var loggedInTitleLabel: CustomLabel!
    @IBOutlet weak var emailLabel: CustomLabel!
    @IBOutlet weak var passwordTextField: FloatingSecureTextField!
    @IBOutlet weak var confirmButton: CustomButton!
    @IBOutlet weak var logoutButton: CustomButton!
    @IBOutlet weak var resetPasswordButton: CustomButton!
    @IBOutlet weak var passwordErrorLabel: CustomLabel!
    
    // MARK: - Life Cycle
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        self.configureUI()
    }
    
    // MARK: - Actions
    
    @IBAction func confirmButtonTapped(_ sender: Any) {
        self.passwordTextField.resignFirstResponder()
        
        let password = self.passwordTextField.text ?? ""
        
        guard !password.isEmpty else {
            self.passwordTextField.setError()
            self.passwordErrorLabel.text = localizeString("MandatoryField")
            self.passwordErrorLabel.isHidden = false
            return
        }
        
        guard password.count >= 6 else {
            self.passwordTextField.setError()
            self.passwordErrorLabel.text = localizeString("validation_enter_symbols_six")
            self.passwordErrorLabel.isHidden = false
            return
        }
        
        let request = SignInUserRequestData()
        request.email = GeneralService.shared().stored_userEmail
        request.password = password
        self.showPreloader()
        InternalAPIRequest { [weak self] resp, error in
            guard let resp = resp as? SignInUserResponseObject else {
                self?.hidePreloader()
                self?.presentMessageDialogWithAction(
                    title: localizeString("Oops"),
                    message: localizeString("CommonError"),
                    image: .init(resource: .feedError),
                    actionTitle: localizeString("Cancel"),
                )
                return
            }

            if let responseError = resp.error {
                self?.hidePreloader()
                self?.passwordTextField.setError()
                self?.passwordErrorLabel.text = responseError
                self?.passwordErrorLabel.isHidden = false
                return
            }
            
            if let error = error {
                self?.hidePreloader()
                self?.presentMessageDialogWithAction(
                    title: localizeString("Oops"),
                    message: localizeString("CommonError") + " " + (error.localizedDescription),
                    image: .init(resource: .feedError),
                    actionTitle: localizeString("Cancel"),
                )
                return
            }

            GeneralService.shared().device_token_number = resp.system.telematicsUserId
            GeneralService.shared().device_token_number = resp.system.telematicsUserId
            GeneralService.shared().jwt_token_number = resp.system.accessToken
            GeneralService.shared().refresh_token_number = resp.system.refreshToken
            GeneralService.shared().firebase_user_id = resp.system.firebaseId
            GeneralService.shared().stored_userEmail = resp.personal.email
            GeneralService.shared().stored_userPhone = resp.personal.phoneNumber
            GeneralService.shared().stored_firstName = resp.personal.firstName
            GeneralService.shared().stored_lastName = resp.personal.lastName
            GeneralService.shared().stored_birthday = resp.personal.birthday
            GeneralService.shared().stored_clientId = resp.personal.clientId
            GeneralService.shared().stored_profilePictureLink = resp.personal.profileImage
            
            let simpleMode = resp.system.simpleMode?.boolValue ?? false
            GeneralService.shared().simpleMode = simpleMode
            
            GeneralService.shared().loadProfileLocally { [weak self] in
                self?.hidePreloader()
                self?.dismiss(animated: true)
            }
        }.sign(inUser: request)
    }
    
    @IBAction func logoutButtonTapped(_ sender: Any) {
        GeneralService.shared().logout()
    }
    
    @IBAction func resetPasswordButtonTapped(_ sender: Any) {
        self.passwordTextField.resignFirstResponder()
        let requestData = ResetPasswordRequestData()
        requestData.user_email = GeneralService.shared().stored_userEmail
        
        self.showPreloader()
        InternalAPIRequest { [weak self] resp, error in
            self?.hidePreloader()
            if let error = error {
                self?.presentMessageDialogWithAction(
                    title: localizeString("Oops"),
                    message: localizeString("CommonError") + " " + (error.localizedDescription),
                    image: .init(resource: .feedError),
                    actionTitle: localizeString("Cancel"),
                )
                return
            }
            
            self?.presentMessageDialogWithAction(
                title: localizeString("Successfully"),
                message: localizeString("PasswordHasReset"),
                image: .init(resource: .carServiceGreenCheckmark),
                actionTitle: localizeString("Ok"),
            )
        }.resetPassword(requestData)
    }
    
    // MARK: - Private
    
    private func configureUI() {
        self.passwordErrorLabel.isHidden = true
        self.titleLabel.text = localizeString("ExpiredSessionTitle")
        self.detailsLabel.text = localizeString("ExpiredSessionDesc")
        self.loggedInTitleLabel.text = localizeString("LoggedInAsUser")
        self.passwordTextField.placeholder = localizeString("EnterPasswordPlaceholder")
        self.passwordTextField.delegate = self
        self.passwordTextField.returnKeyType = .done
        self.resetPasswordButton.setTitle(localizeString("ResetPassword"), for: [])
        self.confirmButton.setTitle(localizeString("ConfirmButtonTitle"), for: [])
        self.logoutButton.setTitle(localizeString("LogoutInsteadButtonTitle"), for: [])
        
        // MARK: - Fill data
        self.emailLabel.text = GeneralService.shared().stored_userEmail ?? ""
    }
    
}

extension ExpiredSessionViewController: UITextFieldDelegate {
    
    public func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    public func textFieldDidBeginEditing(_ textField: UITextField) {
        self.passwordErrorLabel.text = ""
        self.passwordErrorLabel.isHidden = true
    }
    
}
