//
//  BottomSheetFactory.swift
//  MuseumsMapDemo
//
//  Created by Grigory G. on 21.11.24.
//

import UIKit
import RxRelay

// MARK: - BottomSheetFactory Protocol
protocol BottomSheetFactory {
    
    // MARK: - Create
    func makeSelectionSheet(
        viewModel: SelectMuseumViewModel,
        onSelect: @escaping (SelectableMapItem) -> Void,
        onConfirm: @escaping (SelectableMapItem) -> Void
    ) -> SelectionBottomSheetController
}

// MARK: - BottomSheetFactory Implementation
final class BottomSheetFactoryImpl: BottomSheetFactory {
    
    // MARK: - Public Methods
    func makeSelectionSheet(
        viewModel: SelectMuseumViewModel,
        onSelect: @escaping (SelectableMapItem) -> Void,
        onConfirm: @escaping (SelectableMapItem) -> Void
    ) -> SelectionBottomSheetController {
        
        let sheet = SelectionBottomSheetController()
        
        configureData(sheet, viewModel: viewModel)
        configureActions(sheet, onSelect: onSelect, onConfirm: onConfirm)
        configurePresentation(sheet)
        
        return sheet
    }
    
    // MARK: - Private Configuration
    private func configureData(
        _ sheet: SelectionBottomSheetController,
        viewModel: SelectMuseumViewModel
    ) {
        sheet.data.accept(viewModel.items.value)
        
        if let selected = viewModel.selectedItem.value {
            sheet.select(item: selected)
        }
    }
    
    private func configureActions(
        _ sheet: SelectionBottomSheetController,
        onSelect: @escaping (SelectableMapItem) -> Void,
        onConfirm: @escaping (SelectableMapItem) -> Void
    ) {
        sheet.onSelect = onSelect
        sheet.onConfirm = onConfirm
    }
    
    private func configurePresentation(_ sheet: SelectionBottomSheetController) {
        if let sheetController = sheet.sheetPresentationController {
            let detent = UISheetPresentationController.Detent.custom {
                _ in Constants.UI.bottomSheetHeight
            }
            
            sheetController.detents = [detent]
            sheetController.largestUndimmedDetentIdentifier = detent.identifier
            sheetController.prefersGrabberVisible = false
        }
        
        sheet.isModalInPresentation = true
    }
}
