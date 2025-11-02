//
//  Endpoints.swift
//  list-details2
//
//  Created by Askar Mustafin on 02.11.2025.
//

enum Endpoint {
    case randomItem

    var path: String {
        switch self {
        case .randomItem: return "/v1/images/search"
        }
    }
}
