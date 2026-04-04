//
//  SelectMuseumViewController.swift
//  MuseumsMapDemo
//
//  Created by Grigory G. on 21.11.24.
//

import SnapKit
import RxSwift
import RxRelay
import YandexMapsMobile
import Foundation

struct Constants {

    // Map gestures
    static let requiredTapNumbers: Int = 2

    // Zoom / map tuning
    static let defaultMultiplier: Float = 1.0
    static let multiplierStep: Float = 0.1
    static let selectedPointOffsetMeters: Double = 150
    
    static let mapWidthDegrees: Double = 360.0
    static let mapHeightDegrees: Double = 180.0

    // UI
    static let bottomSheetHeight: CGFloat = 300
    
    static let museumIconName = "building.columns.fill"
}

// MARK: - Map Manager Delegate
protocol MuseumMapManagerDelegate: AnyObject {
    func didSelectStore(_ store: SelectableMapItem)
}

final class SelectMuseumViewController: UIViewController {
    
    // MARK: - Private properties
    private weak var coordinator: SelectMuseumCoordinator?
    private let viewModel: SelectMuseumViewModel
    private var bottomSheetVC: SelectionBottomSheetController?
    private let factory: BottomSheetFactory = BottomSheetFactoryImpl()
    
    private let disposeBag = DisposeBag()
    private var multiplier: Float = Constants.defaultMultiplier
    private var bottomConstraint: Constraint?
    private var selectedPoint: YMKPoint?
    
    // MARK: - UI properties
    private lazy var mapView: YMKMapView = {
        guard let view = YMKMapView(frame: view.bounds, vulkanPreferred: true) else { return YMKMapView()}
        view.mapWindow.map.mapType = .vectorMap
        view.mapWindow.map.isRotateGesturesEnabled = false
        view.mapWindow.map.isZoomGesturesEnabled = false
        return view
    }()
    
    private lazy var mapManager: MuseumMapManager = {
        let manager = MuseumMapManager(mapView: mapView, viewModel: viewModel)
        manager.delegate = self
        return manager
    }()
    
    // MARK: - Initializers
    init(viewModel: SelectMuseumViewModel,
         coordinator: SelectMuseumCoordinator) {
        self.viewModel = viewModel
        self.coordinator = coordinator
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - ViewController Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        presentBottomSheet()
        setupUI()
        bind()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        viewModel.input.onNext(.viewDidAppear)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        if mapView.frame.size.width > 0 && mapView.frame.size.height > 0 {
            mapManager.setupLocations(point: nil, multiplier: 1)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        viewModel.input.onNext(.viewWillDisappear)
    }
    
    // MARK: - Bottom Sheet
    private func presentBottomSheet() {
        let sheet = factory.makeSelectionSheet(
            viewModel: viewModel,
            onSelect: { [weak self] store in
                guard let self else { return }
                
                let point = YMKPoint(latitude: store.lat, longitude: store.lng)
                self.selectedPoint = point
                
                if self.multiplier == 1.0 {
                    self.multiplier += Constants.multiplierStep
                }
                
                self.mapManager.setupLocations(point: point, multiplier: self.multiplier)
            },
            onConfirm: { [weak self] item in
                self?.didSelectItem(item)
            }
        )
        
        present(sheet, animated: true)
        bottomSheetVC = sheet
    }
    
    func dismissBottomSheet() {
        bottomSheetVC?.dismiss(animated: true)
        bottomSheetVC = nil
    }
    
    private func presentBottomSheetIfNeeded() {
        guard bottomSheetVC == nil else { return }
        presentBottomSheet()
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        view.addSubviews(mapView)
        
        mapView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    // MARK: - Bindings
    private func bind() {
        viewModel.output.subscribe(onNext: {[unowned self] event in
            switch event {
            case .selectItem(let store):
                DispatchQueue.main.async {
                    if self.multiplier == 1.0 {
                        self.multiplier += Constants.multiplierStep
                    }
                    self.mapManager.setupLocations(point: YMKPoint(latitude: store.lat, longitude: store.lng),
                                                   multiplier: self.multiplier)
                }
                
                let point = YMKPoint(latitude: store.lat, longitude: store.lng)
                mapManager.setupLocations(point: point, multiplier: self.multiplier)
                self.selectedPoint = YMKPoint(latitude: store.lat, longitude: store.lng)
            case .reloadMap(let museum):
                ///Implement map reload logic if needed
                DispatchQueue.main.async {
                    self.mapManager.setupLocations(point: nil, multiplier: self.multiplier)
                }
                print(museum)
            case .reloadList(let museum):
                self.bottomSheetVC?.data.accept(museum)
            case .openDetails(let item):
                print(item)
            }
        }).disposed(by: disposeBag)
        
        viewModel.isSheetVisible
            .distinctUntilChanged()
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] visible in
                guard let self else { return }
                if visible {
                    self.presentBottomSheetIfNeeded()
                } else {
                    self.dismissBottomSheet()
                }
            })
            .disposed(by: disposeBag)
    }
    
    // MARK: - Map Helpers
    private func adjustedPointForScreenOffset(_ point: YMKPoint, map: YMKMap, offsetY: CGFloat) -> YMKPoint {
        
        let zoom = map.cameraPosition.zoom
        
        let metersPerPixel = 156543.03392 *
        cos(point.latitude * .pi / 180) /
        pow(2.0, Double(zoom))
        
        let metersOffset = Double(offsetY) * metersPerPixel
        let latitudeOffset = metersOffset / 111_320.0
        
        return YMKPoint(
            latitude: point.latitude + latitudeOffset,
            longitude: point.longitude
        )
    }
    
    func placemarkWillMoveToCenter(store: SelectableMapItem?, height: Int) {
        if multiplier == 1.0 {
            multiplier += Constants.multiplierStep
        }
        guard let store = store else { return }
        let point = YMKPoint(latitude: store.lat, longitude: store.lng)
        selectedPoint = point
        mapManager.setupLocations(point: point, multiplier: multiplier)
    }
    
    // MARK: - Actions
    func didSelectItem(_ item: SelectableMapItem) {
        viewModel.input.onNext(.confirmSelection(item))
    }
    
    func popViewController() {
        bottomConstraint?.update(inset: 0)
        navigationController?.popViewController(animated: true)
    }
}

// MARK: - MuseumMapManagerDelegate
extension SelectMuseumViewController: MuseumMapManagerDelegate {
    func didSelectStore(_ store: SelectableMapItem) {
        bottomSheetVC?.handleSelection(store)
        viewModel.input.onNext(.selectMapItem(store))
    }
}
