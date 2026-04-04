//
//  SelectionBottomSheetController.swift
//  MuseumsMapDemo
//
//  Created by Grigory G. on 21.11.24.
//

import UIKit
import RxSwift
import RxCocoa
import SnapKit

final class SelectionBottomSheetController: UIViewController {
    
    // MARK: - UI
    let tableView: UITableView = {
        let tableView = UITableView()
        tableView.showsVerticalScrollIndicator = false
        tableView.alwaysBounceVertical = true
        return tableView
    }()
    
    private let actionButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .black
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = Constants.UI.cornerRadius
        button.titleLabel?.font = Constants.Typography.buttonFont
        return button
    }()
    
    private let headerLabel: UILabel = {
        let label = UILabel()
        label.font = Constants.Typography.headerFont
        label.textColor = .label
        return label
    }()
    
    private let topDivider: UIView = {
        let view = UIView()
        view.backgroundColor = .separator
        return view
    }()
    
    private lazy var headerContainer: UIView = {
        let view = UIView()
        view.addSubviews(topDivider)
        
        topDivider.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(Constants.BottomSheet.dividerHeight)
        }
        
        return view
    }()
    
    // MARK: - State
    private var selectedItem: SelectableMapItem? {
        didSet { updateButtonState() }
    }
    
    private let disposeBag = DisposeBag()
    let data = BehaviorRelay<[SelectableMapItem]>(value: [])
    
    var onSelect: ((SelectableMapItem) -> Void)?
    var onConfirm: ((SelectableMapItem) -> Void)?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bind()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        setupHeaderDivider()
    }
}

private extension SelectionBottomSheetController {
    // MARK: - Setup
    func setupUI() {
        view.backgroundColor = .systemBackground
        
        headerLabel.text = Constants.BottomSheet.headerTitle
        actionButton.setTitle(Constants.BottomSheet.buttonTitle, for: .normal)
        
        setupTableView()
        setupButton()
        setupLayout()
    }
    
    func setupTableView() {
        tableView.register(UITableViewCell.self,
                           forCellReuseIdentifier: Constants.BottomSheet.cellId)
        tableView.contentInset.bottom = Constants.BottomSheet.tableBottomInset
    }
    
    func setupButton() {
        actionButton.addTarget(self,
                               action: #selector(didTapConfirm),
                               for: .touchUpInside)
        updateButtonState()
    }
    
    func setupLayout() {
        view.addSubviews(headerLabel, tableView, actionButton)
        
        headerLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(Constants.BottomSheet.headerTopOffset)
            make.centerX.equalToSuperview()
        }
        
        tableView.snp.makeConstraints { make in
            make.top.equalTo(headerLabel.snp.bottom).offset(Constants.BottomSheet.spacing)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        actionButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(Constants.BottomSheet.horizontalInset)
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(Constants.BottomSheet.bottomInset)
            make.height.equalTo(Constants.BottomSheet.buttonHeight)
        }
    }
    
    func setupHeaderDivider() {
        headerContainer.frame = CGRect(
            x: 0,
            y: 0,
            width: tableView.frame.width,
            height: Constants.BottomSheet.dividerHeight
        )
        tableView.tableHeaderView = headerContainer
    }
    
    // MARK: - Actions
    @objc private func didTapConfirm() {
        guard let selectedItem else { return }
        onConfirm?(selectedItem)
    }
}

private extension SelectionBottomSheetController {
    // MARK: - Binding
    func bind() {
        data
            .bind(to: tableView.rx.items(cellIdentifier: Constants.BottomSheet.cellId)) { [weak self] _, item, cell in
                guard let self else { return }
                
                let isSelected = self.selectedItem?.id == item.id
                
                cell.textLabel?.text = item.name
                cell.selectionStyle = .none
                
                cell.textLabel?.font = isSelected
                ? Constants.Typography.cellMainFont
                : Constants.Typography.cellSecondaryFont
                
                cell.textLabel?.textColor = isSelected
                ? .label
                : .secondaryLabel
                
                cell.accessoryType = isSelected ? .checkmark : .none
                cell.tintColor = .black
            }
            .disposed(by: disposeBag)
        
        tableView.rx.modelSelected(SelectableMapItem.self)
            .subscribe(onNext: { [weak self] store in
                self?.handleSelection(store)
            })
            .disposed(by: disposeBag)
    }
}

extension SelectionBottomSheetController {
    // MARK: - Selection
    func handleSelection(_ store: SelectableMapItem) {
        selectedItem = store
        onSelect?(store)
        
        tableView.reloadData()
        scrollToSelectedItem(store)
    }
    
    func select(item: SelectableMapItem) {
        guard data.value.contains(where: { $0.id == item.id }) else { return }
        handleSelection(item)
    }
    
    func scrollToSelectedItem(_ item: SelectableMapItem) {
        guard let index = data.value.firstIndex(where: { $0.id == item.id }) else { return }
        
        let indexPath = IndexPath(row: index, section: 0)
        
        DispatchQueue.main.async {
            self.tableView.scrollToRow(at: indexPath, at: .middle, animated: true)
        }
    }
    
    // MARK: - State
    func updateButtonState() {
        let isSelected = selectedItem != nil
        
        actionButton.isHidden = !isSelected
        actionButton.isEnabled = isSelected
        actionButton.alpha = isSelected ? 1.0 : 0.5
    }
}
