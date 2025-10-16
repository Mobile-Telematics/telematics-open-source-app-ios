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

public class StrictModeViewController: BaseViewController {
    
    // MARK: - Properties
    private var appModel: TelematicsAppModel?
    
        
    private lazy var refreshControl: UIRefreshControl = {
        let control = UIRefreshControl()
        control.tintColor = UIColor(resource: .borderGray)
        return control
    }()
    
    private var permissionPopup: GeneralPermissionsPopupDelegate?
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
        
        self.permissionPopup = GeneralPermissionsPopupDelegate.init(on: self.view)
        self.permissionPopup?.delegate = self
        self.permissionPopup?.dismissOnBackgroundTap = false
        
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
        self.permissionsContainerView.isHidden = !RPPermissionsWizard.isAllRequiredPermissionsGranted()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(willEnterForeground),
            name: UIApplication.willEnterForegroundNotification,
            object: nil
        )
    }
    
    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !PreferencesService.shared.userDoneWizard {
            self.showWizzard()
            return
        }
        
        self.showPermissionPopupIfNeeded()
    }
    
    private func showPermissionPopupIfNeeded() {
        if !RPPermissionsWizard.isAllRequiredPermissionsGranted() {
            let gpsStatus = CLLocationManager.authorizationStatus()
            let gpsGranted = gpsStatus == .authorizedAlways || gpsStatus == .authorizedWhenInUse
            
            let motionStatus = CMMotionActivityManager.authorizationStatus()
            let motionGranted = motionStatus == .authorized
            
            self.permissionPopup?.disabledGPS = !gpsGranted
            self.permissionPopup?.disabledMotion = !motionGranted
            
            UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
                DispatchService.dispatchAsyncOperation { [weak self] in
                    self?.permissionPopup?.disabledPush = settings.authorizationStatus != .authorized
                    self?.permissionPopup?.showPopup()
                }
            }
        } else {
            self.permissionPopup?.hidePopup()
        }
    }
    
    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(
            self,
            name: UIApplication.willEnterForegroundNotification,
            object: nil
        )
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
            RPEntry.instance.disableTracking = !PreferencesService.shared.telematicsShiftModeActivated
            
            if RPEntry.instance.isTrackingActive() {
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
            let isTrackingActive = RPEntry.instance.isTrackingActive()
            if isTrackingActive {
                RPEntry.instance.stopTracking()
                RPEntry.instance.disableTracking = true
            } else {
                RPEntry.instance.disableTracking = false
                RPEntry.instance.startPersistentTracking()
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
            self.userNameLbl.text = self.appModel?.userFullName ?? ""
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
    
    private func showWizzard() {
        RPSettings.returnInstance().wizardNextButtonBgColor = UIColor(resource: .mainGreen)
        RPSettings.returnInstance().appName = "Zenroad"
        
        if BaseConfigurator.sharedInstance().sdkEnableELM {
            RPPermissionsWizard.returnInstance().setupBluetoothEnabled()
        }
        
        RPPermissionsWizard.returnInstance().launch { [weak self] result in
            self?.configureTelematicsSDK()
            PreferencesService.shared.userDoneWizard = true
            
            let isAllRequiredPermissionsGranted = RPPermissionsWizard.isAllRequiredPermissionsGranted()
            self?.permissionsContainerView.isHidden = !isAllRequiredPermissionsGranted
            if isAllRequiredPermissionsGranted {
                DispatchService.dispatchAsyncOperation { [weak self] in
                    self?.congratulationsPopup?.showCongratulationsPopup()
                }
            }
        }
        
        RPPermissionsWizard.returnInstance().setupHandlers { granted, error in
            if granted {
                UIApplication.shared.registerForRemoteNotifications()
            }
            self.permissionPopup?.disabledPush = !granted
        } motionManagerResponce: { granted, error in
            self.permissionPopup?.disabledMotion = !granted
        } locationManagerResponce: { status in
            let granted = status == .authorizedAlways || status == .authorizedWhenInUse
            self.permissionPopup?.disabledGPS = !granted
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
    
    @objc
    private func willEnterForeground() {
        self.showPermissionPopupIfNeeded()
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
        guard let virtualDeviceToken = GeneralService.shared().device_token_number else {
            return
        }
        RPEntry.instance.virtualDeviceToken = virtualDeviceToken
        
        RPEntry.instance.enableELM(BaseConfigurator.sharedInstance().sdkEnableELM)
        
        let tripRecordMode = PreferencesService.shared.telematicsRecordMode
        let shiftModeActivated = PreferencesService.shared.telematicsShiftModeActivated
        
        switch tripRecordMode {
        case .disabled:
            RPEntry.instance.disableTracking = true
            RPEntry.instance.setEnableSdk(false)
        case .shiftMode:
            RPEntry.instance.setEnableSdk(shiftModeActivated)
            RPEntry.instance.disableTracking = !shiftModeActivated
        case .onDemand:
            RPEntry.instance.setEnableSdk(true)
            RPEntry.instance.disableTracking = true
        case .alwaysOn:
            RPEntry.instance.setEnableSdk(true)
            RPEntry.instance.disableTracking = false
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
                if RPEntry.instance.isTrackingActive() {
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

extension StrictModeViewController: GeneralPermissionsPopupProtocol {
    
    public func gpsButtonAction(_ popupView: GeneralPermissionsPopup!, button: UIButton!) {
        TelematicsAppPrivacyRequestManager.gotoApplicationSystemSettings()
    }
    
    public func motionButtonAction(_ popupView: GeneralPermissionsPopup!, button: UIButton!) {
        TelematicsAppPrivacyRequestManager.gotoApplicationSystemSettings()
    }
    
    public func pushButtonAction(_ popupView: GeneralPermissionsPopup!, button: UIButton!) {
        TelematicsAppPrivacyRequestManager.gotoApplicationSystemSettings()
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
