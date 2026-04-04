//
//  MuseumDetailViewModel.swift
//  MuseumsMapDemo
//
//  Created by Grigory G. on 21.11.24.
//

import RxCocoa

// MARK: - Museum Detail ViewModel
final class MuseumDetailViewModel {
    
    // MARK: Output
    let data: Driver<MuseumDetailViewData>
    
    // MARK: Init
    init(item: SelectableMapItem) {
        let viewData = MuseumDetailViewData(
            title: item.name,
            latitude: item.lat,
            longitude: item.lng
        )
        
        self.data = Driver.just(viewData)
    }
}
