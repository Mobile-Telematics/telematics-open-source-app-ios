//
//  DashboardAPIRoutes.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 11/12/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

public enum DashboardAPIRoutes {
    
    public static func getDashboardStatistics(
        requestModel: DashboardStatisticsRequestModel
    ) -> APIRoute<DashboardStatisticsResponseModel> {
        var route = APIRoute(decoder: DataToDashboardStatisticsResponseDecoder())
        route.routeURL = "https://opensource.telematicssdk.com/mobileapp/v1/dashboard"
        route.method = .post
        route.needAuthorization = true
        route.encoding = JSONEncoding()
        route.parameters = requestModel.asParameters()
        return route
    }
    
}
