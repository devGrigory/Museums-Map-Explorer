//
//  MuseumDetailViewController.swift
//  MuseumsMapDemo
//
//  Created by Grigory G. on 21.11.24.
//

import UIKit
import SnapKit
import RxSwift
import RxCocoa

// MARK: - Museum Detail ViewController
final class MuseumDetailViewController: UIViewController {
    
    // MARK: UI Components
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .title2)
        label.numberOfLines = 0
        label.textColor = .label
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.numberOfLines = 0
        label.textColor = .secondaryLabel
        return label
    }()
    
    // MARK: Dependencies
    private let viewModel: MuseumDetailViewModel
    
    // MARK: Memory Management
    private let disposeBag = DisposeBag()
    
    // MARK: Init
    init(viewModel: MuseumDetailViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
        
        setupUI()
        bind()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: Setup UI
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubviews(titleLabel, subtitleLabel)
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(16)
            make.leading.trailing.equalToSuperview().inset(16)
        }
        
        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(16)
        }
    }
    
    // MARK: Binding
    private func bind() {
        
        viewModel.data
            .map { $0.title }
            .drive(titleLabel.rx.text)
            .disposed(by: disposeBag)
        
        viewModel.data
            .map { "Lat: \($0.latitude)\nLng: \($0.longitude)" }
            .drive(subtitleLabel.rx.text)
            .disposed(by: disposeBag)
    }
}
