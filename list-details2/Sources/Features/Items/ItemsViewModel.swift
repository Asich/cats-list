//
//  ItemViewModel.swift
//  list-details2
//
//  Created by Askar Mustafin on 02.11.2025.
//

import Foundation
import Combine

final class ItemsViewModel: ObservableObject {
    @Published private(set) var items: [Item] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: String?

    private let repo: ItemsRepository
    private var bag = Set<AnyCancellable>()

    init(repo: ItemsRepository) { self.repo = repo }

    func onAppear() { load() }
    func onPullToRefresh() { load(force: true) }

    private func load(force: Bool = false) {
        isLoading = true
        error = nil
        
        let count = 10
        let concurrency = 4
        
        (0..<count).map { _ in repo.fetchRandomItem().retry(1) }
            .publisher
            .flatMap(maxPublishers: .max(concurrency)) { $0 }
            .collect(10)
            .map { Array($0.prefix(10)) }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                        self?.isLoading = false
                        if case .failure(let e) = completion { self?.error = e.localizedDescription }
                    } receiveValue: { [weak self] items in
                        self?.items = items
                    }
                    .store(in: &bag)
    }
}
