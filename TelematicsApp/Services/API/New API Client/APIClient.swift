//
//  APIClient.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

extension Notification.Name {
    public static let APIReachabilityStatusChanged = Notification.Name(rawValue: "APIReachabilityStatusChangedNotification")
}

@objc public class APIClient: NSObject, URLRequestPreparator, AuthTokenReceiver, URLSessionDelegate {
    
    // MARK: - Singleton
    
    @objc public static let shared = APIClient()
    
    // MARK: - Properties
 
    private var session: URLSession!
    private var reachabilityManager: NetworkReachabilityManager?
    private var isListening: Bool = false
    
    public var token: AuthToken? {
        guard
            let jwtToken = GeneralService.shared().jwt_token_number,
            let refreshToken = GeneralService.shared().refresh_token_number
        else {
            return nil
        }
        
        return .init(jwtToken: jwtToken, refreshToken: refreshToken)
    }
    
    @objc public var isReachable: Bool {
        if let reachabilityManager = reachabilityManager, isListening {
            return reachabilityManager.isReachable
        }
        return true
    }
    
    // MARK: - Constructor/Destructor
    
    private override init() {
        super.init()
        initServices()
    }
    
    private func initServices() {
        let sessionConfig = URLSessionConfiguration.default
        sessionConfig.timeoutIntervalForRequest = 30
        sessionConfig.timeoutIntervalForResource = 30
        session = URLSession(
            configuration: sessionConfig,
            delegate: self,
            delegateQueue: nil
        )
        reachabilityManager = NetworkReachabilityManager(
            host: "www.apple.com"
        )
    }
    
    deinit {
        stopReaching()
        reachabilityManager = nil
    }
    
    // MARK: - Methods
    @objc
    public func refreshToken(completion: @escaping (_ newJWTToken: String?, _ newRefreshToken: String?) -> Void) {
        let jwtToken = GeneralService.shared().jwt_token_number
        let refreshToken = GeneralService.shared().refresh_token_number
        
        guard let jwtToken, let refreshToken else {
            completion(nil, nil)
            return
        }
        let refreshData = RefreshTokenRequestData()
        refreshData.accessToken = jwtToken
        refreshData.refreshToken = refreshToken
        
        MainApiRequest { response, error in
            if let error {
                print(error)
                completion(nil,nil)
                return
            }
            
            guard let loginResponse = response as? LoginResponse else {
                completion(nil,nil)
                return
            }
            
            guard
                let status = loginResponse.status,
                let statusValue = Int(status),
                statusValue != 400,
                let result = loginResponse.result,
                let newJWTTokenObject = result.accessToken,
                let newJWTToken = newJWTTokenObject.token,
                let newRefreshToken = result.refreshToken
            else {
                completion(nil,nil)
                return
            }
            
            GeneralService.shared().refreshJWToken(newJWTToken, andRefreshToken: newRefreshToken)
            completion(newJWTToken, newRefreshToken)
        }.refreshJWToken(refreshData)
    }
    
    public func makeRequest<T>(route: APIRoute<T>, completion: @escaping (Result<T, APIError>) -> Void) {
        let request = APIRequest<T>(
            session: session,
            route: route
        )
        request.urlRequestPreparator = self
        request.authTokenReceiver = self
        
        request.response { result in
            switch result {
            case .success(let success):
                completion(.success(success))
            case .failure(let failure):
                switch failure {
                case .unsupportedVersion:
                    DispatchService.dispatchAsyncOperation {
                        guard let vc = UnsupportedVersionViewController.initViewController(from: .unsupportedVersion) else {
                            return
                        }
                        UIApplication.topViewController()?.present(vc, animated: true)
                    }
                case .notAuthorized:
                    DispatchService.dispatchAsyncOperation {
                        guard let vc = ExpiredSessionViewController.initViewController(from: .expiredSession) else {
                            return
                        }
                        UIApplication.topViewController()?.present(vc, animated: true)
                    }
                default:
                    completion(.failure(failure))
                }
            }
        }
    }
    
    // MARK: - Reachability
    
    @objc
    public func startReaching() {
        if let reachabilityManager = reachabilityManager {
            isListening = true
            reachabilityManager.startListening { status in
                DispatchQueue.main.async {
                    NotificationCenter.default.post(
                        name: .APIReachabilityStatusChanged,
                        object: nil,
                        userInfo: nil
                    )
                }
            }
        }
    }
    
    @objc
    public func stopReaching() {
        if let reachabilityManager = reachabilityManager {
            reachabilityManager.stopListening()
        }
        isListening = false
    }
    
    // MARK: - URL Request Preparator
    
    public func prepare(
        urlRequest: URLRequest
    ) -> URLRequest {
        var request = urlRequest
        
        request.setContentType("application/json")
        request.setAgent(Bundle.main.bundleIdentifier ?? "")
        request.setClientPlatform("IOS")
        
        let info = Bundle.main.infoDictionary
        let appVersion = info?["CFBundleShortVersionString"] as? String ?? "Unknown"
        request.setClientVersion(appVersion)
        
        return request
    }
    
    public func receive() -> AuthToken? {
        token
    }
}
