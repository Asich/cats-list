//
//  ItemsRepositoryImpl.swift
//  list-details2
//
//  Created by Askar Mustafin on 02.11.2025.
//

import Foundation
import Combine

final class ItemsRepositoryImpl: ItemsRepository {
    private let api: APIClient
    init(api: APIClient) { self.api = api }

    func fetchRandomItem() -> AnyPublisher<Item, Error> {
        api.get([ItemDTO].self, Endpoint.randomItem)
        .map { dtos in dtos.map { $0.toDomain() } }
         .tryMap { items -> Item in
             guard let first = items.first else {
                 throw URLError(.badServerResponse)
             }
             return first
         }
        .eraseToAnyPublisher()
    }

    // трюк для generic сигнатуры выше
    private func get<T: Decodable>(_ type: T.Type, _ endpoint: Endpoint) -> AnyPublisher<T, Error> {
        api.get(endpoint)
    }
}

// удобный generic прокси
private extension APIClient {
    func get<T: Decodable>(_ _: T.Type, _ endpoint: Endpoint) -> AnyPublisher<T, Error> {
        get(endpoint)
    }
}
