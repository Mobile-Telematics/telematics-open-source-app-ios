//
//  LogBookViewController.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 29/05/2025.
//  Copyright © 2025 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation
import MagicalRecord

public class LogBookViewController: BaseViewController {
        
    private var appModel: TelematicsAppModel?
    var email: String?
    var startDate: Date?
    var endDate: Date?
    var units: LogBookUnit?
    var dateFormat: LogBookDateFormat?
    var reportFormat: LogBookReportFormat = .csv
    var typeOfReport: LogBookTypeOfReport?
    
    // MARK: - Outlets
    
    @IBOutlet weak var emailTF: FloatingSearchTextField!
    @IBOutlet weak var startDateTF: FloatingSearchTextField!
    @IBOutlet weak var endDateTF: FloatingSearchTextField!
    @IBOutlet weak var unitsTF: FloatingSearchTextField!
    @IBOutlet weak var dateFormatTF: FloatingSearchTextField!
    @IBOutlet weak var typeOfReportTF: FloatingSearchTextField!
    
    // MARK: - Life Cycle
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        
        self.appModel = TelematicsAppModel.mr_findFirst(byAttribute: "current_user", withValue: 1)
        self.emailTF.text = self.appModel?.userEmail
        self.email = self.appModel?.userEmail
        bindPickers()
    }
    
    // MARK: - Actions
    
    @IBAction func backButtonTapped(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func submitButtonTapped(_ sender: Any) {
        guard let startDate, let endDate else {
            self.presentMessageDialogWithAction(
                title: localizeString("Oops"),
                message: localizeString("Start date and End date can not be empty"),
                image: UIImage(resource: .feedError),
                actionTitle: localizeString("Ok")
            )
            return
        }
        
        guard let email, !email.isEmpty else {
            self.presentMessageDialogWithAction(
                title: localizeString("Oops"),
                message: localizeString("Email can not be empty"),
                image: UIImage(resource: .feedError),
                actionTitle: localizeString("Ok")
            )
            return
        }
        
        let gregorianCalendar = Calendar(identifier: .gregorian)
        let components = gregorianCalendar.dateComponents([.day], from: startDate, to: endDate)
        let componentsDay = components.day ?? 0
        if componentsDay <= 0 {
            self.presentMessageDialogWithAction(
                title: localizeString("Oops"),
                message: localizeString("End date can not be less than Start day"),
                image: UIImage(resource: .feedError),
                actionTitle: localizeString("Ok")
            )
            return
        }
        
        if componentsDay > 90 {
            self.presentMessageDialogWithAction(
                title: localizeString("Oops"),
                message: localizeString("The period cannot be more than 90 days"),
                image: UIImage(resource: .feedError),
                actionTitle: localizeString("Ok")
            )
            return
        }
        
        guard let units else {
            self.presentMessageDialogWithAction(
                title: localizeString("Oops"),
                message: localizeString("Units can not be empty"),
                image: UIImage(resource: .feedError),
                actionTitle: localizeString("Ok")
            )
            return
        }
        
        guard let dateFormat else {
            self.presentMessageDialogWithAction(
                title: localizeString("Oops"),
                message: localizeString("Date format can not be empty"),
                image: UIImage(resource: .feedError),
                actionTitle: localizeString("Ok")
            )
            return
        }
        
        guard let typeOfReport else {
            self.presentMessageDialogWithAction(
                title: localizeString("Oops"),
                message: localizeString("Report type can not be empty"),
                image: UIImage(resource: .feedError),
                actionTitle: localizeString("Ok")
            )
            return
        }
        
        let request = LogBookRequest(
            email: email,
            startDate: startDate,
            endDate: endDate,
            units: units,
            dateFormat: dateFormat,
            reportFormat: reportFormat,
            typeOfReport: typeOfReport
        )
        let route = LogbookAPIRoutes.exportLogBook(request: request)
        
        self.showPreloader()
        APIClient.shared.makeRequest(route: route) { [weak self] result in
            DispatchService.dispatchAsyncOperation { [weak self] in
                self?.hidePreloader()
                switch result {
                case .success(let result):
                    self?.presentMessageDialogWithAction(
                        title: localizeString("Success"),
                        message: result.message ?? localizeString("Thank you for your request! We are now generating your trip log. It will be sent to your registered email address shortly."),
                        image: UIImage(resource: .carServiceGreenCheckmark),
                        actionTitle: localizeString("Ok")
                    ) { [weak self] _ in
                        self?.navigationController?.popViewController(animated: true)
                    }
                case .failure(let failure):
                    switch failure {
                    case .notAuthorized, .unsupportedVersion:
                        break
                    default:
                        self?.presentMessageDialogWithAction(
                            title: localizeString("Oops"),
                            message: failure.localizedDescription,
                            image: UIImage(resource: .feedError),
                            actionTitle: localizeString("Ok")
                        )
                    }
                }
            }
        }
    }
    
    // MARK: - Private
    
    private func bindPickers() {
        TextFieldInputBinder.bindDatePicker(
            to: startDateTF,
            maxDate: Date()
        ) { [weak self] startDate in
            self?.startDate = startDate
            self?.startDateTF.text = startDate.readableDateString
        }
        
        TextFieldInputBinder.bindDatePicker(
            to: endDateTF,
            maxDate: Date()
        ) { [weak self] endDate in
            self?.endDate = endDate
            self?.endDateTF.text = endDate.readableDateString
        }
        
        TextFieldInputBinder.bindPicker(
            to: unitsTF,
            items: LogBookUnit.allCases.map { $0.localizedDescription }
        ) { [weak self] index in
            self?.units = LogBookUnit.allCases[index]
            self?.unitsTF.text = self?.units?.localizedDescription
        }
        
        TextFieldInputBinder.bindPicker(
            to: dateFormatTF,
            items: LogBookDateFormat.allCases.map { $0.localizedDescription }
        ) { [weak self] index in
            self?.dateFormat = LogBookDateFormat.allCases[index]
            self?.dateFormatTF.text = self?.dateFormat?.localizedDescription
        }
        
        TextFieldInputBinder.bindPicker(
            to: typeOfReportTF,
            items: LogBookTypeOfReport.allCases.map { $0.localizedDescription }
        ) { [weak self] index in
            self?.typeOfReport = LogBookTypeOfReport.allCases[index]
            self?.typeOfReportTF.text = self?.typeOfReport?.localizedDescription
        }
    }
}
