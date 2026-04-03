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
        let items: [SelectableMapItem] = [
            MockMapItem(id: 1,
                        lat: 59.940006,
                        lng: 30.313497,
                        name: "State Hermitage Museum"),
            
            MockMapItem(id: 2,
                        lat: 59.939832,
                        lng: 30.314560,
                        name: "Winter Palace (Hermitage Complex)"),
            
            MockMapItem(id: 3,
                        lat: 59.954111,
                        lng: 30.355391,
                        name: "Russian Museum"),
            
            MockMapItem(id: 4,
                        lat: 59.949463,
                        lng: 30.316232,
                        name: "Peter and Paul Fortress Museum"),
            
            MockMapItem(id: 5,
                        lat: 59.932784,
                        lng: 30.343044,
                        name: "Fabergé Museum")
        ]
        
        return .just(items).delay(.milliseconds(200), scheduler: MainScheduler.instance)
    }
}
