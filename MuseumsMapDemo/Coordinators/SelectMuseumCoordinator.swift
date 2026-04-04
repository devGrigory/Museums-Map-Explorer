//
//  SelectMuseumCoordinator.swift
//  MuseumsMapDemo
//
//  Created by Grigory G. on 21.11.24.
//

import RxSwift
import RxRelay
import UIKit

// MARK: - Select Museum Coordinator
final class SelectMuseumCoordinator {
    
    // MARK: Dependencies
    private let navigationController: UINavigationController
    private weak var selectVC: SelectMuseumViewController?
    
    // MARK: Memory
    private let disposeBag = DisposeBag()
    
    // MARK: Init
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }
    
    // MARK: Start Flow
    func start() {
        let viewModel = SelectMuseumViewModelImpl()
        
        viewModel.output
            .subscribe(onNext: { [weak self] event in
                guard let self else { return }
                
                switch event {
                    
                case .openDetails(let item):
                    self.openMuseumDetails(item: item)
                    
                default:
                    break
                }
            })
            .disposed(by: disposeBag)
        
        let viewController = SelectMuseumViewController(
            viewModel: viewModel,
            coordinator: self
        )
        
        self.selectVC = viewController
        navigationController.setViewControllers([viewController], animated: false)
    }
}

// MARK: - Navigation
extension SelectMuseumCoordinator {
    
    func openMuseumDetails(item: SelectableMapItem) {
        let viewModel = MuseumDetailViewModel(item: item)
        let vc = MuseumDetailViewController(viewModel: viewModel)
        
        navigationController.pushViewController(vc, animated: true)
    }
    
    func close() {
        navigationController.popViewController(animated: true)
    }
}
