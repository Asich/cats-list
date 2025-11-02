//
//  APIClient.swift
//  list-details2
//
//  Created by Askar Mustafin on 02.11.2025.
//

import Foundation
import Combine

protocol APIClient {
    func get<T: Decodable>(_ endpoint: Endpoint) -> AnyPublisher<T, Error>
}

final class DefaultAPIClient: APIClient {
    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder

    init(baseURL: URL,
         session: URLSession = .shared,
         decoder: JSONDecoder = {
             let d = JSONDecoder()
             d.dateDecodingStrategy = .iso8601
             return d
         }()) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = decoder
    }

    func get<T: Decodable>(_ endpoint: Endpoint) -> AnyPublisher<T, Error> {
        let url = baseURL.appendingPathComponent(endpoint.path)
        var req = URLRequest(url: url)
        req.httpMethod = "GET"

        return session.dataTaskPublisher(for: req)
            .tryMap { output -> Data in
                guard let response = output.response as? HTTPURLResponse,
                      200..<300 ~= response.statusCode else {
                    throw URLError(.badServerResponse)
                }
                return output.data
            }
            .decode(type: T.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}
