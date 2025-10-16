//
//  LogbookAPIRoutes.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 29/05/2025.
//  Copyright © 2025 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

public enum LogbookAPIRoutes {
    
    public static func exportLogBook(request: LogBookRequest) -> APIRoute<LogBookResponse> {
        var route = APIRoute(decoder: LogBookResponseDecoder())
        route.routeURL = "https://opensource.telematicssdk.com/mobileapp/v1/exports/trip-logbook"
        route.method = .post
        route.needAuthorization = true
        route.encoding = JSONEncoding()
        route.parameters = request.asParameters()
        return route
    }
    
}
