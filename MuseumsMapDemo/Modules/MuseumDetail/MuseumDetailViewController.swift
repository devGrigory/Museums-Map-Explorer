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
        label.font = Constants.Detail.titleFont
        label.numberOfLines = 0
        label.textColor = .label
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = Constants.Detail.subtitleFont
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
            make.top.equalTo(view.safeAreaLayoutGuide).offset(Constants.Detail.topOffset)
            make.leading.trailing.equalToSuperview().inset(Constants.Detail.horizontalInset)
        }
        
        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(Constants.Detail.verticalSpacing)
            make.leading.trailing.equalToSuperview().inset(Constants.Detail.horizontalInset)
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
