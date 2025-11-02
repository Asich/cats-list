//
//  Item.swift
//  list-details2
//
//  Created by Askar Mustafin on 02.11.2025.
//

import Foundation

struct Item: Identifiable, Equatable {
    let id: String
    let url: URL?
    let width: Float?
    let height: Float?
}

struct ItemDTO: Decodable {
    let id: String
    let url: String?
    let width: Float?
    let height: Float?
    
    func toDomain() -> Item {
        Item(
            id: id,
            url: url.flatMap(URL.init(string:)),
            width: width,
            height: height
        )
    }
}
