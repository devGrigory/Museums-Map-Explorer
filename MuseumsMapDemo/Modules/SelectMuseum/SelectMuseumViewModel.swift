//
//  SelectMuseumViewModel.swift
//  MuseumsMapDemo
//
//  Created by Grigory G. on 21.11.24.
//

import RxSwift
import RxRelay

// MARK: - DataSource
protocol SelectMuseumViewModelDataSource {
    var items: BehaviorRelay<[SelectableMapItem]> { get }
    var isSheetVisible: BehaviorRelay<Bool> { get }
    var selectedItem: BehaviorRelay<SelectableMapItem?> { get }
}

// MARK: - Input
enum SelectMuseumInputEvent {
    case viewDidAppear
    case viewWillDisappear
    case selectMapItem(SelectableMapItem)
    case confirmSelection(SelectableMapItem)
}

// MARK: - Input Contract
protocol SelectMuseumViewModelInput {
    var input: PublishSubject<SelectMuseumInputEvent> { get }
}

// MARK: - Output
enum SelectMuseumOutputEvent {
    case reloadMap([SelectableMapItem])
    case reloadList([SelectableMapItem])
    case selectItem(SelectableMapItem)
    case openDetails(SelectableMapItem)
}

// MARK: - Output Contract
protocol SelectMuseumViewModelOutput {
    var output: PublishSubject<SelectMuseumOutputEvent> { get }
}

// MARK: - Type Alias
typealias SelectMuseumViewModel =
    SelectMuseumViewModelInput &
    SelectMuseumViewModelOutput &
    SelectMuseumViewModelDataSource

// MARK: - ViewModel Implementation
final class SelectMuseumViewModelImpl: SelectMuseumViewModel {
    
    // MARK: - Input / Output
    let input = PublishSubject<SelectMuseumInputEvent>()
    let output = PublishSubject<SelectMuseumOutputEvent>()
    
    // MARK: - DataSource
    let items = BehaviorRelay<[SelectableMapItem]>(value: [])
    let selectedItem = BehaviorRelay<SelectableMapItem?>(value: nil)
    let isSheetVisible = BehaviorRelay<Bool>(value: true)
    
    // MARK: - Private
    private let disposeBag = DisposeBag()
    
    // MARK: - Museum Repository
    private let repository: MuseumRepository
    
    // MARK: - Init
    init(repository: MuseumRepository = MockMuseumRepository()) {
        self.repository = repository
        bind()
    }
}

private extension SelectMuseumViewModelImpl {
    // MARK: - Binding
    private func bind() {
        input
            .subscribe(onNext: { [weak self] event in
                guard let self else { return }
                
                switch event {
                case .viewDidAppear:
                    handleViewDidAppear()
                case .viewWillDisappear:
                    break
                    
                case .selectMapItem(let item):
                    selectItem(item)
                case .confirmSelection(let item):
                    confirmItem(item)
                }
            })
            .disposed(by: disposeBag)
    }
}

private extension SelectMuseumViewModelImpl {
    // MARK: - Events
    func handleViewDidAppear() {
        if items.value.isEmpty {
            load()
        }
        isSheetVisible.accept(true)
    }
    
    func selectItem(_ item: SelectableMapItem) {
        selectedItem.accept(item)
        output.onNext(.selectItem(item))
    }
    
    func confirmItem(_ item: SelectableMapItem) {
        selectedItem.accept(item)
        output.onNext(.openDetails(item))
        isSheetVisible.accept(false)
    }
}

private extension SelectMuseumViewModelImpl {
    // MARK: - Loading
    private func load() {
        repository.fetchMuseums()
            .subscribe(onSuccess: { [weak self] items in
                guard let self else { return }
                
                self.items.accept(items)
                
                self.output.onNext(.reloadMap(items))
                self.output.onNext(.reloadList(items))
            })
            .disposed(by: disposeBag)
    }
}
