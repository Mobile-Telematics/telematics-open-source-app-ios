//
//  StrictModeViewController.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 09/07/2025.
//  Copyright © 2025 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation
import UIKit
import MagicalRecord
import SDWebImage
import TelematicsSDK
import CoreMotion
import CoreLocation
import SnapKit
import Intercom
import UserNotifications

public class StrictModeViewController: BaseViewController {
    
    // MARK: - Properties
    private var appModel: TelematicsAppModel?
    
        
    private lazy var refreshControl: UIRefreshControl = {
        let control = UIRefreshControl()
        control.tintColor = UIColor(resource: .borderGray)
        return control
    }()
    
//    private var permissionPopup: GeneralPermissionsPopupDelegate?
    private var congratulationsPopup: CongratulationsPopupDelegate?
    
    // MARK: - Outlets
    @IBOutlet weak var scrollView: CustomScrollView!
    @IBOutlet weak var profileContainerView: UIView!
    @IBOutlet weak var userNameLbl: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var avatarImg: UIImageView!
    @IBOutlet weak var tripRecordingModeContainerView: UIView!
    
    //Annual Driving Summary
    @IBOutlet weak var annualDrivingSummaryContainerView: UIView!
    @IBOutlet weak var annualTotalTripsLabel: UILabel!
    @IBOutlet weak var annualMileageLabel: UILabel!
    @IBOutlet weak var annualTotalDrivenHoursLabel: UILabel!
    
    //Trip record mode
    @IBOutlet weak var recordModeActionButton: BorderButton!
    @IBOutlet weak var recordModeSeparatorView: UIView!
    @IBOutlet weak var recordModeContainerView: BorderView!
    @IBOutlet weak var recordModeLabel: UILabel!
    
    //Demo hint
    @IBOutlet weak var demoHintView: GradientView!
    
    //Permissions
    @IBOutlet weak var permissionsContainerView: BorderView!
    
    
    // MARK: - Life Cycle
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        
        self.appModel = TelematicsAppModel.mr_findFirst(byAttribute: "current_user", withValue: 1)
        self.configurePermissionWizzard()
        self.configureRecordModeGestures()
        self.configureProfileGestures()
        
        if !PreferencesService.shared.hasRunBefore {
            PreferencesService.shared.hasRunBefore = true
            self.showPreloader()
            self.fetchStatistics()
        } else {
            self.updateDataFromCacheForDashboard()
        }
        
        if PreferencesService.shared.userDoneWizard {
            self.configureTelematicsSDK()
        }
        
        self.congratulationsPopup = CongratulationsPopupDelegate.init(on: self.view)
        self.congratulationsPopup?.delegate = self
        self.congratulationsPopup?.dismissOnBackgroundTap = true
        
        if !BaseConfigurator.sharedInstance().enableDashboardTripRecordingMode {
            self.tripRecordingModeContainerView.isHidden = true
        }
        
        if !BaseConfigurator.sharedInstance().enableDashboardAnnualSummary {
            self.annualDrivingSummaryContainerView.isHidden = true
        }
        
        refreshControl.addTarget(
            self,
            action: #selector(handleRefreshControl),
            for: .valueChanged
        )
        self.scrollView.refreshControl = refreshControl
        
        if !PreferencesService.shared.userDoneWizard {
            self.showWizzard()
        }
        
        self.view.backgroundColor = UIColor(resource: .primaryBaseBlue)
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(userInfoUpdated),
            name: NSNotification.Name("updateUserInfo"),
            object: nil
        )
    }
    
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.updateUserTopViewUI()
        self.permissionsContainerView.isHidden = !RPEntry.instance.isAllRequiredPermissionsAndSensorsGranted()

    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
            
    }
    
    @IBAction func chatButtonTapped(_ sender: Any) {
        self.chatWithUser(appModel: self.appModel)
    }
    
    @IBAction func settingsBtnClick(_ sender: Any) {
        let settingsStoryboard = UIStoryboard(name: "Settings", bundle: nil)
        guard let settingsVC = settingsStoryboard.instantiateInitialViewController() else {
            return
        }
        settingsVC.navigationController?.isNavigationBarHidden = true
        settingsVC.isModalInPresentation = true
        self.present(settingsVC, animated: true)
    }
    
    @IBAction func recordModeActionButtonTapped(_ sender: Any) {
        HapticEngineManager.shared.triggerImpactFeedback(style: .soft)
        let recordMode = PreferencesService.shared.telematicsRecordMode
        let shiftModeActivated = PreferencesService.shared.telematicsShiftModeActivated
        switch recordMode {
            
        case .disabled, .alwaysOn:
            break
        case .shiftMode:
            PreferencesService.shared.telematicsShiftModeActivated = !shiftModeActivated
            RPEntry.instance.setDisableTracking(disableTracking: !PreferencesService.shared.telematicsShiftModeActivated)
            
            if RPEntry.instance.isTracking() {
                RPEntry.instance.stopTracking()
            }
            if PreferencesService.shared.telematicsShiftModeActivated {
                RPEntry.instance.setEnableSdk(true)
            } else {
                RPEntry.instance.setEnableSdk(false)
            }
            self.configureRecordModeUI(
                tripRecordMode: recordMode,
                shiftModeActivated: PreferencesService.shared.telematicsShiftModeActivated
            )
        case .onDemand:
            if RPEntry.instance.isTracking() {
                RPEntry.instance.stopTracking()
                RPEntry.instance.setDisableTracking(disableTracking: true)
            } else {
                RPEntry.instance.setDisableTracking(disableTracking: false)
                RPEntry.instance.startTrackAsPersistent()
            }
            self.configureRecordModeUI(
                tripRecordMode: recordMode,
                shiftModeActivated: PreferencesService.shared.telematicsShiftModeActivated
            )
        }
    }
    
    // MARK: - Private
    
    private func chatWithUser(appModel: TelematicsAppModel?) {
        guard let appModel else {
            return
        }
        
        let userAttributes = ICMUserAttributes()
        userAttributes.userId = GeneralService.shared().device_token_number
        userAttributes.name = appModel.userFullName ?? ""
        userAttributes.email = appModel.userEmail ?? ""
        userAttributes.phone = appModel.userPhone ?? ""
        
        Intercom.loginUser(with: userAttributes) { result in
            switch result {
            case .success():
                print("Intercom Success")
            case .failure(let error):
                print("Intercom Error: \(error.localizedDescription)")
            }
        }
        
        Intercom.present()
    }
    
    private func updateUserTopViewUI() {
        if let userFullName = self.appModel?.userFullName {
            self.userNameLbl.text = userFullName
            self.emailLabel.text = self.appModel?.userEmail ?? ""
        } else {
            self.userNameLbl.text = self.appModel?.userEmail ?? ""
            self.emailLabel.text = ""
        }
        
        if let userPhotoData = self.appModel?.userPhotoData {
            self.avatarImg.image = UIImage(data: userPhotoData)
        }
    }
    
    @objc
    private func userInfoUpdated() {
        DispatchService.dispatchAsyncOperation { [weak self] in
            self?.appModel = TelematicsAppModel.mr_findFirst(byAttribute: "current_user", withValue: 1)
            self?.updateUserTopViewUI()
        }
    }
    
    @objc
    private func handleRefreshControl() {
        self.fetchStatistics()
    }
    
    private func configurePermissionWizzard() {
        RPPermissionsWizard.instance.setAppName("Zenroad")
        RPPermissionsWizard.instance.setMissingPermissionsAlertEnabled(true)
        let defaultWizardConfig = RPPermissionsWizardConfiguration.defaultConfiguration()
        
        let theme = RPPermissionsWizardTheme(
            backgroundColor: UIColor(resource: .backgroundLightGray),
            gradientStartColor: UIColor(resource: .backgroundLightGray),
            gradientEndColor: UIColor(resource: .backgroundLightGray),
            titleTextColor: UIColor(resource: .textBlack),
            bodyTextColor: UIColor(resource: .textDarkGray),
            primaryElementColor: UIColor(resource: .mainGreen),
            secondaryElementColor: UIColor(resource: .mainWhite),
            buttonTextColor: UIColor(resource: .mainWhite),
            cardBackgroundColor: UIColor(resource: .mainWhite),
            successElementColor: UIColor(resource: .mainGreen),
            warningElementColor: UIColor(resource: .errorRed),
            secondaryButtonTextColor: UIColor(resource: .textDarkGray),
            secondaryButtonBackgroundColor: .clear,
            statusIndicatorTextColor: UIColor(resource: .mainWhite),
            modalScrimColor: UIColor(resource: .mainBlack).withAlphaComponent(0.24)
        )
        
        let wizardConfig = RPPermissionsWizardConfiguration(
            locationWhenInUse: defaultWizardConfig.locationWhenInUse,
            locationAlways: defaultWizardConfig.locationAlways,
            motion: defaultWizardConfig.motion,
            status: defaultWizardConfig.status,
            lightTheme: theme,
            darkTheme: theme
        )
        
        RPPermissionsWizard.instance.configure(wizardConfig)
        
        let defaultAlertConfig = RPPermissionsWizardMissingPermissionsAlertConfiguration.defaultConfiguration()
        let alertConfig = RPPermissionsWizardMissingPermissionsAlertConfiguration(
            title: defaultAlertConfig.title,
            body: defaultAlertConfig.body,
            locationTitle: defaultAlertConfig.locationTitle,
            motionTitle: defaultAlertConfig.motionTitle,
            locationEnabledText: defaultAlertConfig.locationEnabledText,
            locationAlwaysRequiredText: defaultAlertConfig.locationAlwaysRequiredText,
            locationPreciseRequiredText: defaultAlertConfig.locationPreciseRequiredText,
            locationActionNeededText: defaultAlertConfig.locationActionNeededText,
            motionEnabledText: defaultAlertConfig.motionEnabledText,
            motionActionNeededText: defaultAlertConfig.motionActionNeededText,
            fixInSettingsButtonTitle: defaultAlertConfig.fixInSettingsButtonTitle,
            isBlocking: true,
            skipButtonTitle: defaultAlertConfig.skipButtonTitle,
            lightTheme: theme,
            darkTheme: theme
        )
        
        RPPermissionsWizard.instance.configureMissingPermissionsAlert(alertConfig)
    }
    
    private func showWizzard() {
        RPPermissionsWizard.instance.launch { [weak self] wizardGranted in
            self?.requestNotificationPermission { notificationGranted in
                self?.configureTelematicsSDK()
                PreferencesService.shared.userDoneWizard = true
                if RPEntry.instance.isAllRequiredPermissionsAndSensorsGranted() {
                    self?.congratulationsPopup?.showCongratulationsPopup()
                }
            }
        }
    }
    
    private func requestNotificationPermission(completion: @escaping (_ granted: Bool) -> Void) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Permission Error: \(error.localizedDescription)")
            }
            
            DispatchQueue.main.async {
                if granted {
                    UIApplication.shared.registerForRemoteNotifications()
                } else {
                    print("User denied notifications.")
                }
                completion(granted)
            }
        }
    }
    
    private func fetchStatistics() {
        let model = DashboardStatisticsRequestModel.allServices()
        let route = DashboardAPIRoutes.getDashboardStatistics(requestModel: model)
        
        APIClient.shared.makeRequest(route: route) { [weak self] result in
            DispatchService.dispatchAsyncOperation { [weak self] in
                self?.hidePreloader()
                if self?.refreshControl.isRefreshing == true {
                    self?.refreshControl.endRefreshing()
                }
                switch result {
                case .success(let statistics):
                    PreferencesService.shared.dashboardStatistics = statistics
                    let totalDrivenMileageKm = statistics.data?.currentYearStatistics?.first?.mileageKm ?? 0
                    PreferencesService.shared.totalDrivenMileageKm = totalDrivenMileageKm
                    let totalTracksCount = statistics.data?.currentYearStatistics?.first?.driverTripsCount ?? 0
                    PreferencesService.shared.totalTracksCount = totalTracksCount
                    self?.updateUI(for: statistics)
                case .failure(_):
                    self?.updateUI(for: PreferencesService.shared.dashboardStatistics)
                }
            }
        }
    }
        
    private func updateDataFromCacheForDashboard() {
        self.updateUI(for: PreferencesService.shared.dashboardStatistics)
        self.fetchStatistics()
    }
    
    private func updateUI(for statistics: DashboardStatisticsResponseModel?) {
        let minScoringDistance = BaseConfigurator.sharedInstance().needUserDriveDistanceForScoringKm.doubleValue
        let totalDrivingDistance = statistics?.data?.currentYearStatistics?.first?.mileageKm ?? 0
        let isDemoMode = statistics == nil || totalDrivingDistance < minScoringDistance
        
        self.updateAnnualStatisticsUI(statistics: statistics?.data?.currentYearStatistics?.first, isDemoMode: isDemoMode)
        self.updateDemoHintViewUI(isDemoMode: isDemoMode)
    }
    
    private func updateDemoHintViewUI(isDemoMode: Bool) {
        self.demoHintView.isHidden = !isDemoMode
    }
        
    private func updateAnnualStatisticsUI(statistics: DashboardStatisticsResponse?, isDemoMode: Bool) {
        guard BaseConfigurator.sharedInstance().enableDashboardAnnualSummary else {
            self.annualDrivingSummaryContainerView.isHidden = true
            return
        }
        guard !isDemoMode else {
            self.annualDrivingSummaryContainerView.isHidden = true
            return
        }
        self.annualDrivingSummaryContainerView.isHidden = false
        self.annualTotalTripsLabel.text = "\(statistics?.tripsCount ?? 0)"
        
        if BaseConfigurator.sharedInstance().needDistanceInMiles || UserDefaults.standard.bool(forKey: "needDistanceInMiles") {
            self.annualMileageLabel.text = "\(Int(statistics?.mileageMile ?? 0))"
        } else {
            self.annualMileageLabel.text = "\(Int(statistics?.mileageKm ?? 0))"
        }
        
        self.annualTotalDrivenHoursLabel.text = "\(Int(statistics?.drivingTime ?? 0))"
    }
    
    private func configureTelematicsSDK() {
        guard let deviceId = GeneralService.shared().device_token_number else {
            return
        }
        
        do {
            try RPEntry.instance.setDeviceID(deviceId: deviceId)
        } catch {
            self.presentMessageDialogWithAction(
                title: localizeString("Oops"),
                message: localizeString("CommonError") + ": " + error.localizedDescription,
                image: .init(resource: .feedError),
                actionTitle: localizeString("Cancel"),
            )
            return
        }
                
        let tripRecordMode = PreferencesService.shared.telematicsRecordMode
        let shiftModeActivated = PreferencesService.shared.telematicsShiftModeActivated
        
        switch tripRecordMode {
        case .disabled:
            RPEntry.instance.setDisableTracking(disableTracking: true)
            RPEntry.instance.setEnableSdk(false)
        case .shiftMode:
            RPEntry.instance.setEnableSdk(shiftModeActivated)
            RPEntry.instance.setDisableTracking(disableTracking: !shiftModeActivated)
        case .onDemand:
            RPEntry.instance.setEnableSdk(true)
            RPEntry.instance.setDisableTracking(disableTracking: true)
        case .alwaysOn:
            RPEntry.instance.setEnableSdk(true)
            RPEntry.instance.setDisableTracking(disableTracking: false)
        }
        
        self.configureRecordModeUI(
            tripRecordMode: tripRecordMode,
            shiftModeActivated: shiftModeActivated
        )
    }
    
    private func configureRecordModeGestures() {
        let gesture = UITapGestureRecognizer(target: self, action: #selector(recordModeViewTapped))
        self.recordModeContainerView.addGestureRecognizer(gesture)
    }
    
    private func configureProfileGestures() {
        let gesture = UITapGestureRecognizer(target: self, action: #selector(profileViewTapped))
        self.profileContainerView.addGestureRecognizer(gesture)
    }
    
    @objc
    private func recordModeViewTapped() {
        HapticEngineManager.shared.triggerImpactFeedback(style: .soft)
        guard let vc = RecordModeViewController.initViewController(from: .dashboard) else {
            return
        }
        vc.setCurrentRecordMode(
            recordMode: PreferencesService.shared.telematicsRecordMode
        )
        vc.delegate = self
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        self.present(vc, animated: true)
    }
    
    @objc
    private func profileViewTapped() {
        HapticEngineManager.shared.triggerImpactFeedback(style: .soft)
        
        let profileStoryboard = UIStoryboard(name: "Profile", bundle: nil)
        guard let profileVC = profileStoryboard.instantiateInitialViewController() as? ProfileViewController else {
            return
        }
        profileVC.hideBackButton = true
        self.present(profileVC, animated: true)
    }
    
    private func configureRecordModeUI(tripRecordMode: TelematicsRecordMode, shiftModeActivated: Bool) {
        DispatchService.dispatchAsyncOperation { [weak self] in
            self?.recordModeLabel.text = tripRecordMode.localizedTitle
            switch tripRecordMode {
            case .disabled:
                self?.recordModeSeparatorView.isHidden = true
                self?.recordModeActionButton.isHidden = true
            case .shiftMode:
                self?.recordModeSeparatorView.isHidden = false
                self?.recordModeActionButton.isHidden = false
                if shiftModeActivated {
                    self?.recordModeActionButton.setTitle(localizeString("SignOff"), for: [])
                    self?.recordModeActionButton.setActivated()
                } else {
                    self?.recordModeActionButton.setTitle(localizeString("SignOn"), for: [])
                    self?.recordModeActionButton.setDeactivated()
                }
            case .onDemand:
                self?.recordModeSeparatorView.isHidden = false
                self?.recordModeActionButton.isHidden = false
                if RPEntry.instance.isTracking() {
                    self?.recordModeActionButton.setTitle(localizeString("Stop"), for: [])
                    self?.recordModeActionButton.setActivated()
                } else {
                    self?.recordModeActionButton.setTitle(localizeString("Start"), for: [])
                    self?.recordModeActionButton.setDeactivated()
                }
            case .alwaysOn:
                self?.recordModeSeparatorView.isHidden = true
                self?.recordModeActionButton.isHidden = true
            }
        }
    }
}

extension StrictModeViewController: CongratulationsPopupProtocol {
    
    public func okButtonAction(_ popupView: CongratulationsPopup!, button: UIButton!) {
        self.congratulationsPopup?.hideCongratulationsPopup()
    }
    
}

extension StrictModeViewController: RecordModeViewControllerDelegate {
    
    func okButtonTapped() {
        self.configureRecordModeUI(
            tripRecordMode: PreferencesService.shared.telematicsRecordMode,
            shiftModeActivated: PreferencesService.shared.telematicsShiftModeActivated
        )
        self.presentMessageDialogWithAction(
            title: localizeString("Great"),
            message: localizeString("RecordModeSuccessfullyChanged"),
            image: UIImage(resource: .carServiceGreenCheckmark),
            actionTitle: localizeString("Ok")
        )
    }
    
    func cancelButtonTapped() {
        print(#function)
    }
    
}
