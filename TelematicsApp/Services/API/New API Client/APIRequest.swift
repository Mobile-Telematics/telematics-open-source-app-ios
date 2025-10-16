//
//  APIRequest.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

public class APIRequest<T> {
    
    // MARK: - Properties
    private var session: URLSession
    private let route: APIRoute<T>
    private var prepare = true
    
    public weak var urlRequestPreparator: URLRequestPreparator?
    public weak var authTokenReceiver: AuthTokenReceiver?
    
    // MARK: - Constructor/Destructor
    
    public init(
        session: URLSession,
        route: APIRoute<T>
    ) {
        self.session = session
        self.route = route
    }
    
    public func withPreparations(_ prepare: Bool) -> Self {
        self.prepare = prepare
        return self
    }
    
    public func withSession(_ urlSession: URLSession) -> Self {
        self.session = urlSession
        return self
    }
    
    public func response(completion: @escaping (Result<T, APIError>) -> Void) {
        guard let url = URL(string: route.routeURL) else {
            completion(.failure(.encodingFailed))
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = route.method.rawValue
        
        do {
            request = try route.encoding.encode(request, with: route.parameters)
        } catch {
            completion(.failure(.error(error: error)))
            return
        }
        
        if route.needAuthorization {
            if let authTokenReceiver, let token = authTokenReceiver.receive() {
                request.setAuthorizationToken(token.jwtToken)
            } else {
                completion(.failure(.notAuthorized))
                return
            }
        }
        
        if prepare, let preparator = urlRequestPreparator {
            request = preparator.prepare(urlRequest: request)
        }
        
        let task = session.dataTask(with: request) { data, response, error in
            if let error {
                completion(.failure(.error(error: error)))
                return
            }
            
            guard let response = response as? HTTPURLResponse else {
                completion(.failure(.noDataInResponse))
                return
            }
            
            if response.unauthorized {
                APIClient.shared.refreshToken { newJWTToken, newRefreshToken in
                    guard let newJWTToken, newRefreshToken != nil else {
                        completion(.failure(.notAuthorized))
                        return
                    }
                    request.setAuthorizationToken(newJWTToken)
                    
                    self.session.dataTask(with: request) { data, response, error in
                        guard let response = response as? HTTPURLResponse else {
                            completion(.failure(.noDataInResponse))
                            return
                        }
                        
                        if response.unauthorized {
                            completion(.failure(.notAuthorized))
                            return
                        }
                        
                        if response.isBadRequest {
                            completion(.failure(.notAuthorized))
                            return
                        }
                        
                        if response.unsupportedVersion {
                            completion(.failure(.unsupportedVersion))
                            return
                        }
                        
                        if !response.isSuccessful {
                            completion(.failure(.remoteError(statusCode: response.statusCode, message: response.statusString)))
                            return
                        }
                        
                        if let data {
                            let decodedData = String(data: data, encoding: .utf8) ?? ""
                            debugPrint("API RESPONSE: \(decodedData)")
                        }
                        do {
                            let result = try self.route.decoder.decode(response: response, data: data)
                            completion(.success(result))
                        } catch {
                            completion(.failure(.error(error: error)))
                        }
                    }.resume()
                }
                return
            }
            
            if response.forbidden {
                completion(.failure(.forbidden))
                return
            }
            
            if response.isBadRequest {
                completion(.failure(.badRequest))
                return
            }
            
            if response.unsupportedVersion {
                completion(.failure(.unsupportedVersion))
                return
            }
            
            if !response.isSuccessful {
                completion(.failure(.remoteError(statusCode: response.statusCode, message: response.statusString)))
                return
            }
            
            if let data {
                let decodedData = String(data: data, encoding: .utf8) ?? ""
                debugPrint("API RESPONSE: \(decodedData)")
            }
            do {
                let result = try self.route.decoder.decode(response: response, data: data)
                completion(.success(result))
            } catch {
                completion(.failure(.error(error: error)))
            }
        }
        
        task.resume()
    }
}
