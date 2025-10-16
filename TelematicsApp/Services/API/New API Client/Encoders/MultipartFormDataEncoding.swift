//
//  MultipartFormDataEncoding.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

public class MultipartFormDataEncoding: ParameterEncoding {
    
    // MARK: - Auxiliary Classes
    
    public struct FileItemWithData {
        public var data: Data
        public var name: String
        public var fileName: String
        public var mimeType: String
    }
    
    public struct FileItemWithUrl {
        public var fileURL: URL
        public var fileName: String
        public var mimeType: String
    }
    
    // MARK: - Encoding
    
    public func encode(_ urlRequest: URLRequestConvertible, with parameters: Parameters?) throws -> URLRequest {
        var request = try urlRequest.asURLRequest()
        
        let formData = MultipartFormData()
        request.addValue(formData.contentType, forHTTPHeaderField: "Content-Type")
        if let parameters = parameters {
            for (key, value) in parameters {
                if let fileItem = value as? FileItemWithData {
                    formData.append(fileItem.data, withName: fileItem.name, fileName: fileItem.fileName, mimeType: fileItem.mimeType)
                    continue
                }
                
                if let fileItem = value as? FileItemWithUrl {
                    formData.append(fileItem.fileURL, withName: key, fileName: fileItem.fileName, mimeType: fileItem.mimeType)
                    continue
                }
                
                if let fileURL = value as? URL {
                    formData.append(fileURL, withName: key)
                    continue
                }
                
                let formatter = ISO8601DateFormatter()
                if let date = value as? Date, let data = formatter.string(from: date).data(using: .utf8) {
                    formData.append(data, withName: key)
                    continue
                }
                
                if let data = "\(value)".data(using: .utf8) {
                    formData.append(data, withName: key)
                }
            }
        }
        
        let data = try formData.encode()
        request.httpBody = data
        return request
    }
}
