//
//  list_details2App.swift
//  list-details2
//
//  Created by Askar Mustafin on 02.11.2025.
//

import SwiftUI

@main
struct list_details2App: App {
    
    private let api = DefaultAPIClient(
        baseURL: URL(string: "https://api.thecatapi.com")!
    )

    private var repo: ItemsRepositoryImpl {
        ItemsRepositoryImpl(api: api)
    }

    var body: some Scene {
        WindowGroup {
            ItemsView(vm: .init(repo: repo))
        }
    }
}
