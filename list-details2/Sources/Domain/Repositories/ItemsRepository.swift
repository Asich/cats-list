//
//  ItemsRepository.swift
//  list-details2
//
//  Created by Askar Mustafin on 02.11.2025.
//

import Combine

protocol ItemsRepository {
    func fetchRandomItem() -> AnyPublisher<Item, Error>
}
