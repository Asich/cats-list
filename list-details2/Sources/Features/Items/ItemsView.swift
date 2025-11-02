//
//  Item.swift
//  list-details
//
//  Created by Askar Mustafin on 02.11.2025.
//

import SwiftUI
import Combine

struct ItemsView: View {
    @StateObject var vm: ItemsViewModel
    
    init(vm: ItemsViewModel) {
        _vm = StateObject(wrappedValue: vm)
    }
    
    var body: some View {
        GeometryReader(content: { geometry in
            let size = geometry.size
            ScrollView(.horizontal) {
                HStack(spacing: 5) {
                    ForEach(vm.items) { item in
                        
                        GeometryReader(content: { proxy in
                            let cardSize = proxy.size
                            
                            let minX = min(proxy.frame(in: .scrollView).minX * 1.4, proxy.size.width * 1.4)
                            
                            
                            AsyncImage(url: item.url) { phase in
                                switch phase {
                                case .empty:
                                    ProgressView()
                                        .frame(width: cardSize.width, height: cardSize.height)
                                case .success(let image):
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .offset(x: -minX)
                                        .frame(width: proxy.size.width * 2.5)
                                        .frame(width: cardSize.width, height: cardSize.height)
                                case .failure:
                                    EmptyView()
                                @unknown default:
                                    EmptyView()
                                }
                            }
                            .clipShape(.rect(cornerRadius: 15))
                            .shadow(color: .black.opacity(0.25), radius: 8, x: 5, y: 10)
                        })
                        .frame(width: size.width - 100, height: size.height - 50)
                        .scrollTransition(.interactive, axis: .horizontal) {
                            view, phase in
                            view
                                .scaleEffect(phase.isIdentity ? 1 : 0.95)
                        }
                    }
                }
                .padding(.horizontal, 50)
                .scrollTargetLayout()
                .frame(height: size.height, alignment: .top)
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollIndicators(.hidden)
        })
        .frame(height: 500)
        .padding(.horizontal, -15)
        .padding(.top, 10)
        .overlay {
            if vm.isLoading {
                ProgressView()
                    .controlSize(.large)
            }
        }
        .alert("Error", isPresented: .constant(vm.error != nil), actions: {
            Button("OK", role: .cancel) { }
        }, message: { Text(vm.error ?? "") })
        .refreshable { vm.onPullToRefresh() }
        .task { vm.onAppear() }
    }
}

#Preview {
    ItemsView(vm: ItemsViewModel(repo: MockRepo()))
}

struct MockRepo: ItemsRepository {
    private let baseItems: [Item]
    private let latency: TimeInterval
    private let failureRate: Double
    private let queue: DispatchQueue
    
    init() {
        self.baseItems = [
            Item(id: "1",
                 url: URL(string: "https://cdn2.thecatapi.com/images/cvt.jpg"),
                 width: 997,
                 height: 1280),
            Item(id: "2",
                 url: URL(string: "https://cdn2.thecatapi.com/images/10c.jpg"),
                 width: 480,
                 height: 320),
            Item(id: "3",
                 url: URL(string: "https://cdn2.thecatapi.com/images/MTc2Mzc0Mw.jpg"),
                 width: 500,
                 height: 332),
            Item(id: "4",
                 url: URL(string: "https://cdn2.thecatapi.com/images/b9l.jpg"),
                 width: 500,
                 height: 341),
            Item(id: "5",
                 url: URL(string: "https://cdn2.thecatapi.com/images/dj4.jp"),
                 width: 640,
                 height: 480),
        ]
        self.latency = 0.25
        self.failureRate = 0.0
        self.queue = .global(qos: .userInitiated)
    }
    
    func fetchRandomItem() -> AnyPublisher<Item, any Error> {
        simulate {
            baseItems.randomElement()!
        }
    }
    
    private func simulate<T>(_ work: @escaping () throws -> T) -> AnyPublisher<T, Error> {
        Deferred {                         // создаём publisher, который стартует при подписке
            Future { promise in            // один раз выдаёт значение или ошибку
                self.queue.asyncAfter(deadline: .now() + self.latency) {
                    // эмулируем "флаппи" сеть
                    if Double.random(in: 0...1) < self.failureRate {
                        promise(.failure(MockRepoError.simulatedFailure))
                        return
                    }
                    do {
                        // выполняем пользовательскую работу и возвращаем результат
                        let result = try work()
                        promise(.success(result))
                    } catch {
                        promise(.failure(error))
                    }
                }
            }
        }
        .eraseToAnyPublisher()
    }
}

enum MockRepoError: Error {
    case simulatedFailure
}
