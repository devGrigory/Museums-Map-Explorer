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
    // MARK: - Constants
    private enum Constants {
        static let cellId = "Cell"
        static let headerTitle = "Select a museum"
        static let buttonTitle = "Select museum"
        static let headerTopOffset: CGFloat = 12
        static let spacing: CGFloat = 12
        static let buttonHeight: CGFloat = 50
        static let horizontalInset: CGFloat = 16
        static let bottomInset: CGFloat = 12
        static let tableBottomInset: CGFloat = 80
        static let dividerHeight: CGFloat = 1
    }
    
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
        button.layer.cornerRadius = 12
        button.titleLabel?.font = .boldSystemFont(ofSize: 16)
        return button
    }()
    
    private let headerLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 20, weight: .bold)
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
            make.height.equalTo(Constants.dividerHeight)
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
        
        headerLabel.text = Constants.headerTitle
        actionButton.setTitle(Constants.buttonTitle, for: .normal)
        
        setupTableView()
        setupButton()
        setupLayout()
    }
    
    func setupTableView() {
        tableView.register(UITableViewCell.self,
                           forCellReuseIdentifier: Constants.cellId)
        tableView.contentInset.bottom = Constants.tableBottomInset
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
            make.top.equalToSuperview().offset(Constants.headerTopOffset)
            make.centerX.equalToSuperview()
        }
        
        tableView.snp.makeConstraints { make in
            make.top.equalTo(headerLabel.snp.bottom).offset(Constants.spacing)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        actionButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(Constants.horizontalInset)
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(Constants.bottomInset)
            make.height.equalTo(Constants.buttonHeight)
        }
    }
    
    func setupHeaderDivider() {
        headerContainer.frame = CGRect(
            x: 0,
            y: 0,
            width: tableView.frame.width,
            height: Constants.dividerHeight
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
            .bind(to: tableView.rx.items(cellIdentifier: Constants.cellId)) { [weak self] _, item, cell in
                guard let self else { return }
                
                let isSelected = self.selectedItem?.id == item.id
                
                cell.textLabel?.text = item.name
                cell.selectionStyle = .none
                
                cell.textLabel?.font = isSelected
                ? .boldSystemFont(ofSize: 16)
                : .systemFont(ofSize: 16)
                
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
