//
//  SelectableMapItem.swift
//  MuseumsMapDemo
//
//  Created by Grigory G. on 21.11.24.
//

import Foundation
import RxSwift

// MARK: - Map Item
protocol SelectableMapItem {
    var id: Int { get }
    var lat: Double { get }
    var lng: Double { get }
    var name: String { get }
}

// MARK: - Mock Map Item
struct MockMapItem: SelectableMapItem {
    let id: Int
    let lat: Double
    let lng: Double
    let name: String
}

// MARK: - Museum Repository
protocol MuseumRepository {
    func fetchMuseums() -> Single<[SelectableMapItem]>
}

// MARK: - Mock Repository
final class MockMuseumRepository: MuseumRepository {
    
    func fetchMuseums() -> Single<[SelectableMapItem]> {
        return .just(Constants.MockData.museums)
    }
}
