//
//  DashboardViewController.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 12/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation
import UIKit
import MagicalRecord
import SDWebImage
import MUXSDKStats
import AVFoundation
import AVKit
import TelematicsSDK
import CoreMotion
import CoreLocation
import DGCharts
import SnapKit
import Intercom

public class DashboardViewController: BaseViewController {
    
    // MARK: - Properties
    private var appModel: TelematicsAppModel?
//    private var isProfileLoaded = false
//    private var safetyVideoPreviewResponse: GetSafetyVideoPreviewResponseObject?
//    private var safetyVideoContentResponse: GetSafetyVideoContentResponseObject?
    
    private var avController: AVPlayerViewController?
    private var avPlayer: AVPlayer?
    private var playerBinding: MUXSDKPlayerBinding?
    
    private var lineChartView: LineChartView?
    
    private lazy var refreshControl: UIRefreshControl = {
        let control = UIRefreshControl()
        control.tintColor = UIColor(resource: .borderGray)
        return control
    }()
    
    private var statisticsSelectedType: StatisticsSelectedType = .overall {
        didSet {
            let statistics = PreferencesService.shared.dashboardStatistics
            let minScoringDistance = BaseConfigurator.sharedInstance().needUserDriveDistanceForScoringKm.doubleValue
            let totalDrivingDistance = statistics?.data?.currentYearStatistics?.first?.mileageKm ?? 0
            let isDemoMode = statistics == nil || totalDrivingDistance < minScoringDistance
            self.updateStatistics(
                score: statistics?.data?.currentSafetyScore?.first,
                leaderboard: statistics?.data?.leaderboard,
                driveCoins: statistics?.data?.driveCoins?.first,
                isDemoMode: isDemoMode
            )
        }
    }
    
    private var permissionPopup: GeneralPermissionsPopupDelegate?
    private var congratulationsPopup: CongratulationsPopupDelegate?
    
    // MARK: - Outlets
    @IBOutlet weak var scrollView: CustomScrollView!
    @IBOutlet weak var userNameLbl: UILabel!
    @IBOutlet weak var avatarImg: UIImageView!
    @IBOutlet weak var tripRecordingModeContainerView: UIView!
    
    //video tips
    @IBOutlet weak var videoPreviewImageView: UIImageView!
    @IBOutlet weak var videoPreviewLabel: UILabel!
    @IBOutlet weak var videoTipsContainerView: UIView!
    
    //Last trip
    @IBOutlet weak var lastTripView: BorderView!
    @IBOutlet weak var lastTripDrivingTypeImageView: UIImageView!
    @IBOutlet weak var lastTripDrivingTypeLabel: UILabel!
    @IBOutlet weak var lastTripDistanceLabel: UILabel!
    @IBOutlet weak var lastTripStartDateLabel: UILabel!
    @IBOutlet weak var lastTripStartAddressLabel: UILabel!
    @IBOutlet weak var lastTripEndDateLabel: UILabel!
    @IBOutlet weak var lastTripEndAddressLabel: UILabel!
    @IBOutlet weak var lastTripContainerView: UIView!
    
    //statistics
    @IBOutlet weak var statisticsContainerView: UIView!
    @IBOutlet weak var gaugeView: StatisticsGaugeView!
    @IBOutlet weak var statisticsLabel: UILabel!
    @IBOutlet weak var statisticsPageControl: AdvancedPageControlView!
    @IBOutlet weak var statisticsView: BorderView!
    @IBOutlet weak var statiscticsLeftButton: BorderButton!
    @IBOutlet weak var statiscticsRightButton: BorderButton!
    @IBOutlet weak var driveCoinsImageView: UIImageView!
    @IBOutlet weak var driveCoinsCountLabel: UILabel!
    @IBOutlet weak var statisticsRankTitleLabel: UILabel!
    @IBOutlet weak var statisticsRankValueLabel: UILabel!
    
    //Annual Driving Summary
    @IBOutlet weak var annualDrivingSummaryContainerView: UIView!
    @IBOutlet weak var annualTotalTripsLabel: UILabel!
    @IBOutlet weak var annualMileageLabel: UILabel!
    @IBOutlet weak var annualTotalDrivenHoursLabel: UILabel!
    
    //Eco scoring
    @IBOutlet weak var fuelEcoScoreView: EcoScoreView!
    @IBOutlet weak var tiresEcoScoreView: EcoScoreView!
    @IBOutlet weak var brakesEcoScoreView: EcoScoreView!
    @IBOutlet weak var costOfOwnershipEcoScoreView: EcoScoreView!
    @IBOutlet weak var ecoScoringContainerView: UIView!
    
    //Trip record mode
    @IBOutlet weak var recordModeActionButton: BorderButton!
    @IBOutlet weak var recordModeSeparatorView: UIView!
    @IBOutlet weak var recordModeContainerView: BorderView!
    @IBOutlet weak var recordModeLabel: UILabel!
    
    //Driving strakes
    @IBOutlet weak var drivingStrakesContainerView: UIView!
    @IBOutlet weak var drivingStrakesNoSpeedingTripsLabel: UILabel!
    @IBOutlet weak var drivingStrakesSafeManeuversLabel: UILabel!
    
    //Leaderboard
    @IBOutlet weak var leaderboardContainerView: UIView!
    @IBOutlet weak var leaderboardRankLabel: UILabel!
    @IBOutlet weak var leaderboardDescLabel: UILabel!
    
    //14-day score trend
    @IBOutlet weak var scoreTrendContainerView: UIView!
    @IBOutlet weak var scoreTrendChartContainerView: UIView!
    
    //Demo hint
    @IBOutlet weak var demoHintView: GradientView!
    
    // MARK: - Life Cycle
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        
        self.appModel = TelematicsAppModel.mr_findFirst(byAttribute: "current_user", withValue: 1)
        self.configureRecordModeGestures()
        self.configureUI()
        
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
        
//        self.fetchVideoPreview()
//        self.fetchProfile()
        
        self.permissionPopup = GeneralPermissionsPopupDelegate.init(on: self.view)
        self.permissionPopup?.delegate = self
        self.permissionPopup?.dismissOnBackgroundTap = false
        
        self.congratulationsPopup = CongratulationsPopupDelegate.init(on: self.view)
        self.congratulationsPopup?.delegate = self
        self.congratulationsPopup?.dismissOnBackgroundTap = true
        
        if !BaseConfigurator.sharedInstance().enableDashboardTripRecordingMode {
            self.tripRecordingModeContainerView.isHidden = true
        }
        
        if !BaseConfigurator.sharedInstance().enableDashboardStatistics {
            self.statisticsContainerView.isHidden = true
        }
        
        if !BaseConfigurator.sharedInstance().enableDashboardVideo {
            self.videoTipsContainerView.isHidden = true
        }
        
        if !BaseConfigurator.sharedInstance().enableDashboardScoreTrend {
            self.scoreTrendContainerView.isHidden = true
        }
        
        if !BaseConfigurator.sharedInstance().enableDashboardAnnualSummary {
            self.annualDrivingSummaryContainerView.isHidden = true
        }
        
        if !BaseConfigurator.sharedInstance().enableDashboardEcoScore {
            self.ecoScoringContainerView.isHidden = true
        }
        
        if !BaseConfigurator.sharedInstance().enableDashboardLastTrip {
            self.lastTripContainerView.isHidden = true
        }
        
        if !BaseConfigurator.sharedInstance().enableDashboardDrivingStrakes {
            self.drivingStrakesContainerView.isHidden = true
        }
        
        if !BaseConfigurator.sharedInstance().enableDashboardLeaderboard {
            self.leaderboardContainerView.isHidden = true
        }
        
        refreshControl.addTarget(
            self,
            action: #selector(handleRefreshControl),
            for: .valueChanged
        )
        self.scrollView.refreshControl = refreshControl
        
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
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(willEnterForeground),
            name: UIApplication.willEnterForegroundNotification,
            object: nil
        )
    }
    
    public override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        self.gaugeView.setNeedsLayout()
        self.fuelEcoScoreView.setNeedsLayout()
        self.tiresEcoScoreView.setNeedsLayout()
        self.brakesEcoScoreView.setNeedsLayout()
        self.costOfOwnershipEcoScoreView.setNeedsLayout()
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
    
    // MARK: - Actions
    @IBAction func drivingStrakesLearnModeButtonTapped(_ sender: Any) {
        print(#function)
    }
    
    @IBAction func chatButtonTapped(_ sender: Any) {
        self.chatWithUser(appModel: self.appModel)
    }
    
    @IBAction func fullLeaderboardButtonTapped(_ sender: Any) {
        let leaderboardIndex = BaseConfigurator.sharedInstance().leaderboardTabBarNumber.intValue
        self.tabBarController?.selectedIndex = leaderboardIndex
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
    
    @IBAction func statisticsLeftButtonTapped(_ sender: Any) {
        HapticEngineManager.shared.triggerImpactFeedback(style: .soft)
        self.statisticsSelectedType = self.statisticsSelectedType.previous()
    }
    
    @IBAction func statisticsRightButtonTapped(_ sender: Any) {
        HapticEngineManager.shared.triggerImpactFeedback(style: .soft)
        self.statisticsSelectedType = self.statisticsSelectedType.next()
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
    
    private func configureUI() {
        self.configureLineChart()
        self.configureBackground()
        self.configureUserTopView()
        self.configureVideoPreview()
        self.configureLastTrip()
        self.configureStatisticsPageControl()
    }
    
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
        
    private func configureBackground() {
        UIGraphicsBeginImageContextWithOptions(self.view.bounds.size, self.view.isOpaque, 0)
        if let context = UIGraphicsGetCurrentContext() {
            self.view.layer.render(in: context)
            UIImage(named: BaseConfigurator.sharedInstance().mainBackgroundImg)?.draw(in: self.view.bounds)
            let img = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
            if let img {
                self.view.backgroundColor = UIColor(patternImage: img)
            }
        }
    }
    
    private func configureStatisticsPageControl() {
        DispatchService.dispatchAsyncOperation { [weak self] in
            self?.statisticsPageControl.drawer = ExtendedDotDrawer(
                numberOfPages: 6,
                height: 8,
                width: 8,
                space: 8,
                raduis: 8,
                indicatorColor: UIColor(resource: .mainBlue),
                dotsColor: UIColor(resource: .mainWhite),
                isBordered: true,
                borderColor: UIColor(resource: .mainBlue),
                borderWidth: 2,
                indicatorBorderColor: .clear,
                indicatorBorderWidth: 0
            )
        }
    }
    
    private func configureUserTopView() {
        let avatarGesture = UITapGestureRecognizer(
            target: self,
            action: #selector(avatarTapped)
        )
        self.avatarImg.isUserInteractionEnabled = true
        self.avatarImg.addGestureRecognizer(avatarGesture)
    }
    
    private func updateUserTopViewUI() {
        self.userNameLbl.text = self.appModel?.userFullName ?? ""
        if let userPhotoData = self.appModel?.userPhotoData {
            self.avatarImg.image = UIImage(data: userPhotoData)
        }
    }
    
    @objc
    private func userInfoUpdated() {
        DispatchService.dispatchAsyncOperation { [weak self] in
            self?.updateUserTopViewUI()
        }
    }
    
    @objc
    private func handleRefreshControl() {
        self.fetchStatistics()
    }
    
    private func configureVideoPreview() {
        let gesture = UITapGestureRecognizer(
            target: self,
            action: #selector(videoPreviewTapped)
        )
        self.videoPreviewImageView.isUserInteractionEnabled = true
        self.videoPreviewImageView.addGestureRecognizer(gesture)
    }
    
    @objc
    private func videoPreviewTapped() {
        print(#function)
//        self.fetchVideoContent()
    }
    
    private func configureLastTrip() {
        let gesture = UITapGestureRecognizer(
            target: self,
            action: #selector(lastTripContainerTapped)
        )
        self.lastTripView.isUserInteractionEnabled = true
        self.lastTripView.addGestureRecognizer(gesture)
    }
    
    @objc
    private func lastTripContainerTapped() {
        let profileIndex = BaseConfigurator.sharedInstance().feedTabBarNumber.intValue
        self.tabBarController?.selectedIndex = profileIndex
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
            
            if RPPermissionsWizard.isAllRequiredPermissionsGranted() {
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
    
//    private func fetchVideoPreview() {
//        let requestData = GetSafetyVideoPreviewRequestData()
//        requestData.device_id = GeneralService.shared().device_token_number
//        
//        MercurienAPIRequest { [weak self] response, error in
//            DispatchService.dispatchAsyncOperation { [weak self] in
//                guard let resp = response as? GetSafetyVideoPreviewResponseObject else {
//                    return
//                }
//                
//                self?.safetyVideoPreviewResponse = resp
//                let previewMessage = "\(resp.title) \(resp.body)".uppercased()
//                self?.videoPreviewLabel.text = previewMessage
//                
//                guard let url = URL(string: resp.img) else {
//                    return
//                }
//                self?.videoPreviewImageView.sd_setImage(
//                    with: url,
//                    placeholderImage: UIImage(resource: .dashboardVideoPlaceholder)
//                )
//            }
//        }.getSafetyVideoPreview(requestData)
//    }
    
//    private func fetchVideoContent() {
//        guard let safetyVideoPreviewResponse else { return }
//        
//        if let safetyVideoContentResponse,
//           !safetyVideoContentResponse.video_url.isEmpty,
//            let url = URL(string: safetyVideoContentResponse.video_url) {
//            self.showVideoFromUrl(url)
//            return
//        }
//        
//        let requestData = GetSafetyVideoContentRequestData()
//        requestData.video_id = safetyVideoPreviewResponse.video_id
//        
//        self.showPreloader()
//        
//        MercurienAPIRequest { [weak self] response, error in
//            DispatchService.dispatchAsyncOperation { [weak self] in
//                self?.hidePreloader()
//                
//                if error != nil {
//                    self?.presentMessageDialogWithAction(
//                        title: localizeString("Oops"),
//                        message: error?.localizedDescription ?? localizeString("Temporarily unavailable. Try again in a few minutes"),
//                        image: UIImage(resource: .feedError),
//                        actionTitle: localizeString("Ok"),
//                        action: nil
//                    )
//                    return
//                }
//                
//                guard let resp = response as? GetSafetyVideoContentResponseObject else {
//                    return
//                }
//                
//                self?.safetyVideoContentResponse = resp
//                guard let url = URL(string: resp.video_url) else { return }
//                self?.showVideoFromUrl(url)
//            }
//        }.getSafetyVideoContent(requestData)
//    }
    
//    private func showVideoFromUrl(_ videoUrl: URL) {
//        try? AVAudioSession.sharedInstance().setCategory(.playback)
//        
//        let playerItem = AVPlayerItem(url: videoUrl)
//        self.avPlayer = AVPlayer(playerItem: playerItem)
//        
//        NotificationCenter.default.addObserver(
//            self,
//            selector: #selector(playerDidFinishPlaying),
//            name: .AVPlayerItemDidPlayToEndTime,
//            object: playerItem
//        )
//        
//        self.avController = AVPlayerViewController()
//        
//        let envKey = Configurator.sharedInstance().muxEnvKey ?? ""
//        let customData = MUXSDKCustomData()
//        customData.customData1 = GeneralService.shared().device_token_number ?? ""
//        let playerData = MUXSDKCustomerPlayerData(propertyKey: envKey)
//        let videoData = MUXSDKCustomerVideoData()
//        videoData.videoTitle = self.safetyVideoPreviewResponse?.body ?? ""
//        videoData.videoId = self.safetyVideoPreviewResponse?.video_id ?? ""
//        let viewerData = MUXSDKCustomerViewerData()
//        viewerData.viewerApplicationName = Configurator.sharedInstance().productType ?? ""
//        viewerData.viewerDeviceCategory = "iOS"
//        viewerData.viewerDeviceManufacturer = "Mercurien, Inc"
//        let customerData = MUXSDKCustomerData(
//            customerPlayerData: playerData,
//            videoData: nil,
//            viewData: nil,
//            customData: customData,
//            viewerData: nil
//        )
//        
//        guard let avController, let customerData else { return }
//        
//        avController.player = self.avPlayer
//        avController.showsPlaybackControls = true
//        
//        self.playerBinding = MUXSDKStats.monitorAVPlayerViewController(
//            avController,
//            withPlayerName: "PlayerName",
//            customerData: customerData
//        )
//        
//        self.avPlayer?.play()
//        self.present(avController, animated: true)
//    }
    
    @objc
    private func playerDidFinishPlaying() {
        self.avPlayer?.pause()
        self.avController?.dismiss(animated: true)
        NotificationCenter.default.removeObserver(self, name: .AVPlayerItemDidPlayToEndTime, object: nil)
    }
    
    @objc
    private func avatarTapped() {
        let profileIndex = BaseConfigurator.sharedInstance().profileTabBarNumber.intValue
        self.tabBarController?.selectedIndex = profileIndex
    }
        
//    private func fetchProfile() {
//        GeneralService.shared().loadProfile { [weak self] result, error in
//            DispatchService.dispatchAsyncOperation { [weak self] in
//                self?.appModel = TelematicsAppModel.mr_findFirst(byAttribute: "current_user", withValue: 1)
//                self?.isProfileLoaded = true
//            }
//        }
//    }
    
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
    
    private func configureLineChart() {
        lineChartView = LineChartView()
        lineChartView?.translatesAutoresizingMaskIntoConstraints = false
        if let lineChartView {
            self.scoreTrendChartContainerView.addSubview(lineChartView)
        }
        
        lineChartView?.snp.makeConstraints {
            $0.top.left.right.bottom.equalToSuperview()
        }
        
        lineChartView?.rightAxis.enabled = false
        lineChartView?.legend.enabled = false
        lineChartView?.xAxis.enabled = false
        
        let yAxis = lineChartView?.leftAxis
        yAxis?.axisMinimum = -5
        yAxis?.axisMaximum = 105
        yAxis?.drawGridLinesEnabled = true
        yAxis?.gridColor = UIColor(resource: .strokeGray)
        yAxis?.gridLineWidth = 1.0
        yAxis?.gridLineCap = .round
        yAxis?.gridLineDashLengths = [3, 3]
        yAxis?.drawLabelsEnabled = false
        yAxis?.drawAxisLineEnabled = false
        lineChartView?.isUserInteractionEnabled = false
    }
    
    private func updateUI(for statistics: DashboardStatisticsResponseModel?) {
        let minScoringDistance = BaseConfigurator.sharedInstance().needUserDriveDistanceForScoringKm.doubleValue
        let totalDrivingDistance = statistics?.data?.currentYearStatistics?.first?.mileageKm ?? 0
        let isDemoMode = statistics == nil || totalDrivingDistance < minScoringDistance
        
        self.updateStatistics(
            score: statistics?.data?.currentSafetyScore?.first,
            leaderboard: statistics?.data?.leaderboard,
            driveCoins: statistics?.data?.driveCoins?.first,
            isDemoMode: isDemoMode
        )
        self.updateLastTripUI(trip: statistics?.data?.latestTrip?.trips?.first, isDemoMode: isDemoMode)
        self.updateAnnualStatisticsUI(statistics: statistics?.data?.currentYearStatistics?.first, isDemoMode: isDemoMode)
        self.updateEcoScoringUI(ecoScore: statistics?.data?.currentYearEcoScore?.first, isDemoMode: isDemoMode)
        self.updateVideoTipsUI(isDemoMode: isDemoMode)
        self.updateDrivingStrakesUI(isDemoMode: isDemoMode)
        self.updateLeaderboardUI(leaderboard: statistics?.data?.leaderboard, isDemoMode: isDemoMode)
        self.updateScoreTrendUI(scores: statistics?.data?.currentDailySafetyScore ?? [], isDemoMode: isDemoMode)
        self.updateDemoHintViewUI(isDemoMode: isDemoMode)
    }
    
    private func updateDemoHintViewUI(isDemoMode: Bool) {
        self.demoHintView.isHidden = !isDemoMode
    }
    
    private func updateVideoTipsUI(isDemoMode: Bool) {
        guard BaseConfigurator.sharedInstance().enableDashboardVideo else {
            self.videoTipsContainerView.isHidden = true
            return
        }
        self.videoTipsContainerView.isHidden = isDemoMode
    }
    
    private func updateStatistics(
        score: SafetyScoreResponse?,
        leaderboard: LeaderboardResponse?,
        driveCoins: DriveCoinsResponse?,
        isDemoMode: Bool
    ) {
        guard BaseConfigurator.sharedInstance().enableDashboardStatistics else {
            self.statisticsContainerView.isHidden = true
            return
        }
        self.statisticsLabel.text = statisticsSelectedType.text
        
        if isDemoMode {
            self.statiscticsLeftButton.disable()
            self.statiscticsRightButton.disable()
            self.gaugeView.configureDemoMode()
            self.statisticsLabel.textColor = UIColor(resource: .textGray)
            self.statisticsPageControl.drawer.indicatorColor = UIColor(resource: .textGray)
            self.statisticsPageControl.drawer.dotsColor = UIColor(resource: .mainWhite)
            self.statisticsPageControl.drawer.borderColor = UIColor(resource: .textGray)
            self.statisticsPageControl.setPage(0)
            self.driveCoinsImageView.tintColor = UIColor(resource: .textGray)
            self.driveCoinsCountLabel.text = "-"
            self.driveCoinsCountLabel.textColor = UIColor(resource: .textGray)
            self.statisticsRankTitleLabel.textColor = UIColor(resource: .textGray)
            self.statisticsRankValueLabel.text = "-"
            self.statisticsRankValueLabel.textColor = UIColor(resource: .textGray)
            return
        }
        
        self.driveCoinsImageView.tintColor = UIColor(resource: .mainBlue)
        let driveCoinsCount = Int(driveCoins?.totalEarnedCoins ?? 0)
        self.driveCoinsCountLabel.text = "\(driveCoinsCount)"
        self.driveCoinsCountLabel.textColor = UIColor(resource: .mainBlack)
        self.statisticsRankTitleLabel.textColor = UIColor(resource: .mainBlack)
        self.statisticsRankValueLabel.text = "#\(leaderboard?.place ?? 0)"
        self.statisticsRankValueLabel.textColor = UIColor(resource: .mainBlue)
        
        self.statisticsLabel.textColor = UIColor(resource: .mainBlack)
        self.statiscticsLeftButton.enable()
        self.statiscticsRightButton.enable()
        
        self.statisticsPageControl.drawer.indicatorColor = UIColor(resource: .mainBlue)
        self.statisticsPageControl.drawer.dotsColor = UIColor(resource: .mainWhite)
        self.statisticsPageControl.drawer.borderColor = UIColor(resource: .mainBlue)
        self.statisticsPageControl.setPage(statisticsSelectedType.rawValue)
        
        var scoreValue: Double = 0
        switch statisticsSelectedType {
        case .overall:
            scoreValue = score?.safetyScore ?? 0
        case .acceleration:
            scoreValue = score?.accelerationScore ?? 0
        case .braking:
            scoreValue = score?.brakingScore ?? 0
        case .phoneUsage:
            scoreValue = score?.phoneUsageScore ?? 0
        case .speeding:
            scoreValue = score?.speedingScore ?? 0
        case .cornering:
            scoreValue = score?.corneringScore ?? 0
        }
        self.gaugeView.startScoreAnimation(
            for: scoreValue
        )
    }
    
    private func updateLastTripUI(trip: TripResponse?, isDemoMode: Bool) {
        guard BaseConfigurator.sharedInstance().enableDashboardLastTrip else {
            self.lastTripContainerView.isHidden = true
            return
        }
        guard !isDemoMode else {
            self.lastTripContainerView.isHidden = true
            return
        }
        self.lastTripContainerView.isHidden = false
        let startDate = trip?.data?.startDate ?? Date()
        let endDate = trip?.data?.endDate ?? Date()
        
        self.lastTripStartDateLabel.text = startDate.getTripDateString()
        self.lastTripEndDateLabel.text = endDate.getTripDateString()
        
        self.lastTripStartAddressLabel.text = trip?.data?.startAddress ?? ""
        self.lastTripEndAddressLabel.text = trip?.data?.endAddress ?? ""
        self.lastTripDrivingTypeImageView.image = trip?.data?.transportType?.getOriginCodeImage()
        self.lastTripDrivingTypeLabel.text = trip?.data?.transportType?.getOriginCodeText()
        self.lastTripDistanceLabel.text = trip?.statistics?.mileageText ?? ""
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
    
    private func updateDrivingStrakesUI(isDemoMode: Bool) {
        guard BaseConfigurator.sharedInstance().enableDashboardDrivingStrakes else {
            self.drivingStrakesContainerView.isHidden = true
            return
        }
        guard !isDemoMode else {
            self.drivingStrakesContainerView.isHidden = true
            return
        }
        self.drivingStrakesContainerView.isHidden = false
        
        self.drivingStrakesNoSpeedingTripsLabel.text = String(
            format: localizeString("NumberOfTrips"),
            arguments: [17]
        )
        self.drivingStrakesSafeManeuversLabel.text = String(
            format: localizeString("NumberOfTrips"),
            arguments: [17]
        )
    }
    
    private func updateScoreTrendUI(scores: [SafetyScoreResponse], isDemoMode: Bool) {
        guard BaseConfigurator.sharedInstance().enableDashboardScoreTrend else {
            self.scoreTrendContainerView.isHidden = true
            return
        }
        guard !isDemoMode else {
            self.scoreTrendContainerView.isHidden = true
            return
        }
        self.scoreTrendContainerView.isHidden = false
        
        let dataEntries = scores.last14DaysScores().enumerated().map { (index, score) in
            ChartDataEntry(x: Double(index), y: score.safetyScore ?? 0)
        }
        
        let dataSet = LineChartDataSet(entries: dataEntries)
        dataSet.colors = [UIColor(resource: .secondaryGreen)]
        dataSet.drawCirclesEnabled = true
        dataSet.circleRadius = 3
        dataSet.circleColors = [UIColor(resource: .mainGreen)]
        dataSet.lineWidth = 2.5
        dataSet.drawFilledEnabled = true
        dataSet.fillColor = UIColor(resource: .mainGreen)
        dataSet.fillAlpha = 0.1
        dataSet.drawValuesEnabled = false
        dataSet.mode = .cubicBezier
        dataSet.cubicIntensity = 0.1
        dataSet.drawVerticalHighlightIndicatorEnabled = false
        dataSet.drawHorizontalHighlightIndicatorEnabled = false
        
        let data = LineChartData(dataSet: dataSet)
        lineChartView?.data = data
        lineChartView?.setNeedsDisplay()
    }
    
    private func updateLeaderboardUI(leaderboard: LeaderboardResponse?, isDemoMode: Bool) {
        guard BaseConfigurator.sharedInstance().enableDashboardLeaderboard else {
            self.leaderboardContainerView.isHidden = true
            return
        }
        guard !isDemoMode else {
            self.leaderboardContainerView.isHidden = true
            return
        }
        self.leaderboardContainerView.isHidden = false
        self.leaderboardRankLabel.text = "\(leaderboard?.place ?? 0)"
        
        var leaderboardPecentagesLevel: Int = 0
        if let place = leaderboard?.place, let usersNumber = leaderboard?.usersNumber, usersNumber > 0 {
            let percentage = (1 - Double(place) / Double(usersNumber)) * 100
            leaderboardPecentagesLevel = Int(percentage)
        }
        
        let leaderboardAchivementText = String(
            format: localizeString("LeaderboardAchivementText"),
            arguments: [leaderboardPecentagesLevel]
        )
        self.leaderboardDescLabel.text = leaderboardAchivementText
    }
    
    private func updateEcoScoringUI(ecoScore: EcoScoreResponse?, isDemoMode: Bool) {
        guard BaseConfigurator.sharedInstance().enableDashboardEcoScore else {
            self.ecoScoringContainerView.isHidden = true
            return
        }
        guard !isDemoMode else {
            self.ecoScoringContainerView.isHidden = true
            return
        }
        self.ecoScoringContainerView.isHidden = false
        self.fuelEcoScoreView.configure(type: .fuel, percentages: ecoScore?.ecoScoreFuel ?? 0)
        self.tiresEcoScoreView.configure(type: .tires, percentages: ecoScore?.ecoScoreTyres ?? 0)
        self.brakesEcoScoreView.configure(type: .brakes, percentages: ecoScore?.ecoScoreBrakes ?? 0)
        self.costOfOwnershipEcoScoreView.configure(type: .costOfOwnership, percentages: ecoScore?.ecoScoreDepreciation ?? 0)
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

extension DashboardViewController: GeneralPermissionsPopupProtocol {
    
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

extension DashboardViewController: CongratulationsPopupProtocol {
    
    public func okButtonAction(_ popupView: CongratulationsPopup!, button: UIButton!) {
        self.congratulationsPopup?.hideCongratulationsPopup()
    }
    
}

extension DashboardViewController: RecordModeViewControllerDelegate {
    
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
