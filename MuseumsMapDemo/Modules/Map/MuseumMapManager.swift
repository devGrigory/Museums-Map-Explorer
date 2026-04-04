//
//  MuseumMapManager.swift
//  MuseumsMapDemo
//
//  Created by Grigory G. on 21.11.24.
//

import RxSwift
import RxRelay
import YandexMapsMobile

// MARK: - Map Manager -
final class MuseumMapManager: NSObject {
    // MARK: - Properties
    private var mapView: YMKMapView
    private var viewModel: SelectMuseumViewModel
    private var selectedPoint: YMKPoint?
    private var multiplier: Float = Constants.Map.defaultMultiplier
    private var initialZoom: Float?
    
    weak var delegate: MuseumMapManagerDelegate?
    
    // MARK: - Init
    init(mapView: YMKMapView, viewModel: SelectMuseumViewModel) {
        self.mapView = mapView
        self.viewModel = viewModel
        super.init()
        self.setupMapGestures()
    }
    
    // MARK: - Public Methods
    func setupLocations(point: YMKPoint?, multiplier: Float) {
        self.multiplier = multiplier
        var points: [YMKPoint] = []
        let museum = viewModel.items.value
        museum.forEach { store in
            addStorePlacemarkToMap(store: store)
            points.append(YMKPoint(latitude: store.lat, longitude: store.lng))
        }
        
        displayAllPins(mapView.mapWindow.map, points: points, selectedPoint: point, with: multiplier)
    }
    
    // MARK: - Private Setup
    private func setupMapGestures() {
        let omMapTapRecognizer = UITapGestureRecognizer(target: self, action: #selector(handleTapOnMap))
        omMapTapRecognizer.numberOfTapsRequired = Constants.Map.requiredTapNumbers
        mapView.addGestureRecognizer(omMapTapRecognizer)
        
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePanOnMap))
        mapView.addGestureRecognizer(panGesture)
        
        let pinchGesture = UIPinchGestureRecognizer(target: self, action: #selector(handlePinchGesture(_:)))
        mapView.addGestureRecognizer(pinchGesture)
    }
    
    // MARK: - Map Rendering
    private func addStorePlacemarkToMap(store: SelectableMapItem) {
        let map = mapView.mapWindow.map
        /// 1. Configure the SF Symbol (Location pin, for example)
        let config = UIImage.SymbolConfiguration(pointSize: Constants.Map.Icons.pinPointSize, weight: .bold, scale: .medium)
        
        /// 2. Create the image with a specific system name and color
        guard let imagePin = UIImage(systemName: Constants.UI.museumIconName, withConfiguration: config)?
            .withTintColor(.systemBlue, renderingMode: .alwaysOriginal) else { return }
        let placemark = map.mapObjects.addPlacemark()
        
        placemark.geometry = YMKPoint(latitude: store.lat, longitude: store.lng)
        placemark.setIconWith(imagePin)
        placemark.userData = store.id
        placemark.addTapListener(with: self)
    }
    
    private func displayAllPins(_ map: YMKMap, points: [YMKPoint], selectedPoint: YMKPoint?, with multiplier: Float) {
        guard !points.isEmpty else { return }
        
        let latitudes = points.map { $0.latitude }
        let longitudes = points.map { $0.longitude }
        
        guard let minLat = latitudes.min() else { return }
        guard let maxLat = latitudes.max() else { return }
        guard let minLong = longitudes.min() else { return }
        guard let maxLong = longitudes.max() else { return }
        
        guard minLat != maxLat, minLong != maxLong else {
            print("Error: Invalid bounding box with zero area.")
            return
        }
        
        let centerLat = (minLat + maxLat) / 2
        let centerLong = (minLong + maxLong) / 2
        let centerYMKPoint = YMKPoint(latitude: centerLat, longitude: centerLong)
        
        let visibleArea = YMKBoundingBox(
            southWest: YMKPoint(latitude: minLat, longitude: minLong),
            northEast: YMKPoint(latitude: maxLat, longitude: maxLong)
        )
        
        let zoomLevel = getOptimalZoomLevelForCityMuseums(for: visibleArea) * multiplier
        
        let cameraPosition = YMKCameraPosition(
            target: centerYMKPoint,
            zoom: zoomLevel, azimuth: 0, tilt: 0)
        
        guard let selectedPoint = selectedPoint else {
            map.move(
                with: cameraPosition,
                animation: YMKAnimation(type: .smooth, duration: Constants.Map.Animation.smoothDuration),
                cameraCallback: nil
            )
            return
        }
        
        let metersPerPixel = Constants.Map.Math.earthCircumferenceMeters *
        cos(selectedPoint.latitude * .pi / Constants.Map.heightDegrees) /
        pow(2.0, Double(zoomLevel))
        
        let metersOffset = Double(Constants.Map.selectedPointOffsetMeters) * metersPerPixel
        let latitudeOffset = metersOffset / Constants.Map.Math.metersPerDegreeLat
        
        let selectedYMKPoint = YMKPoint(latitude: selectedPoint.latitude - latitudeOffset, longitude: selectedPoint.longitude)
        let selectedPosition = YMKCameraPosition(
            target: selectedYMKPoint,
            zoom: zoomLevel, azimuth: 0, tilt: 0)
        map.move(
            with: selectedPosition,
            animation: YMKAnimation(type: .smooth, duration: Constants.Map.Animation.smoothDuration),
            cameraCallback: nil
        )
    }
    
    private func getOptimalZoomLevelForCityMuseums(for visibleArea: YMKBoundingBox) -> Float {
        let visibleAreaWidth = visibleArea.northEast.longitude - visibleArea.southWest.longitude
        let visibleAreaHeight = visibleArea.northEast.latitude - visibleArea.southWest.latitude
        
        let widthZoomLevel = log2(Constants.Map.widthDegrees / visibleAreaWidth)
        let heightZoomLevel = log2(Constants.Map.heightDegrees / visibleAreaHeight)
        
        let zoomLevel = min(widthZoomLevel, heightZoomLevel)
        /// Assuming 1 to 19 is the zoom range
        let limitedZoomLevel = Float(max(min(zoomLevel, Constants.Map.Math.maxZoom), Constants.Map.Math.minZoom))
        
        return limitedZoomLevel
    }
    
    // MARK: - Map Interaction
    @objc func handleTapOnMap(_ gesture: UITapGestureRecognizer) {
        multiplier += Constants.Map.multiplierStep
        guard let point = selectedPoint else {
            setupLocations(point: nil, multiplier: multiplier)
            return
        }
        setupLocations(point: point, multiplier: multiplier)
    }
    
    @objc private func handlePanOnMap(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: mapView)
        gesture.setTranslation(.zero, in: mapView)
        
        switch gesture.state {
        case .changed:
            moveMap(by: translation)
        default:
            break
        }
    }
    
    @objc private func handlePinchGesture(_ gesture: UIPinchGestureRecognizer) {
        let map = mapView.mapWindow.map
        
        switch gesture.state {
        case .began:
            initialZoom = map.cameraPosition.zoom
        case .changed:
            if let initialZoom = initialZoom {
                let newZoom = initialZoom + log2(Float(gesture.scale))
                mapView.mapWindow.map.move(with: YMKCameraPosition(target: map.cameraPosition.target,
                                                                   zoom: newZoom,
                                                                   azimuth: map.cameraPosition.azimuth,
                                                                   tilt: map.cameraPosition.tilt)
                )
            }
        case .ended, .cancelled, .failed:
            gesture.scale = 1.0
            initialZoom = nil
        default:
            break
        }
    }
    
    private func moveMap(by translation: CGPoint) {
        let map = mapView.mapWindow.map
        /// Current zoom level affects how many meters correspond to 1 screen point
        let currentZoom = map.cameraPosition.zoom
        /// Current center of the map (in geo coordinates)
        let center = map.cameraPosition.target
        
        /// Convert screen movement (points) → meters on earth surface
        /// Formula depends on latitude (because Earth is spherical) and zoom level
        let metersPerPoint = Constants.Map.Math.earthCircumferenceMeters * cos(center.latitude * .pi / Constants.Map.heightDegrees) / pow(2, Double(currentZoom))
        /// Convert vertical movement (Y) → latitude shift
        /// 111_320 meters ≈ 1 degree of latitude
        let latitudeDelta = -Double(translation.y) * metersPerPoint / Constants.Map.Math.earthCircumferenceMeters
        /// Convert horizontal movement (X) → longitude shift
        /// Adjusted by cosine(latitude) because longitude distance shrinks near poles
        let longitudeDelta = Double(translation.x) * metersPerPoint / (Constants.Map.Math.earthCircumferenceMeters * cos(center.latitude * .pi / Constants.Map.heightDegrees))
        /// Calculate new map center after applying translation
        let newTarget = YMKPoint(latitude: center.latitude - latitudeDelta, longitude: center.longitude - longitudeDelta)
        /// Move camera to new position while preserving zoom, rotation, and tilt
        mapView.mapWindow.map.move(with: YMKCameraPosition(target: newTarget,
                                                           zoom: map.cameraPosition.zoom,
                                                           azimuth: map.cameraPosition.azimuth,
                                                           tilt: map.cameraPosition.tilt))
    }
    
    // MARK: - Selection Handling
    private func showPlacemarkDetails(for placemarkID: Int?) {
        guard
            let id = placemarkID,
            let matchedStore = viewModel.items.value.first(where: { $0.id == id })
        else { return }
        
        /// UI only responsibility
        delegate?.didSelectStore(matchedStore)
        
        /// business/navigation event → ViewModel
        viewModel.input.onNext(.selectMapItem(matchedStore))
    }
}

// MARK: - YMKMapObjectTapListener
extension MuseumMapManager: YMKMapObjectTapListener {
    func onMapObjectTap(with mapObject: YMKMapObject, point: YMKPoint) -> Bool {
        if multiplier == 1.0 {
            multiplier += Constants.Map.multiplierStep
        }
        setupLocations(point: point, multiplier: multiplier)
        selectedPoint = point
        if let placemark = mapObject as? YMKPlacemarkMapObject {
            let id = placemark.userData as? Int
            showPlacemarkDetails(for: id)
        }
        return true
    }
}
