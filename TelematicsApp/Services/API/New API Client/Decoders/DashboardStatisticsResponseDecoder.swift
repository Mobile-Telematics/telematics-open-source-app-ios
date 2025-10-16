//
//  DashboardStatisticsResponseDecoder.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

public class DataToDashboardStatisticsResponseDecoder: ResponseDecoder<DashboardStatisticsResponseModel> {
    
    public override func decode(response: HTTPURLResponse, data: Data?) throws -> DashboardStatisticsResponseModel {
        do {
            guard let data = data else {
                throw APIError.noDataInResponse
            }
            
            let response = try JSONDecoder().decode(DashboardStatisticsResponseModel.self, from: data)
            return response
        } catch {
            print("Decoding error: \(error.localizedDescription)")
            throw APIError.invalidDecoder
        }
    }
    
}
