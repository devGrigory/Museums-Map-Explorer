//
//  Constants.swift
//  MuseumsMapDemo
//
//  Created by Grigory G. on 04.04.26.
//

import UIKit

struct Constants {
    
    // MARK: - Map Settings
    struct Map {
        static let requiredTapNumbers: Int = 2
        static let defaultMultiplier: Float = 1.0
        static let multiplierStep: Float = 0.1
        static let selectedPointOffsetMeters: Double = 150
        
        static let widthDegrees: Double = 360.0
        static let heightDegrees: Double = 180.0
        
        // New Constants for MapManager
        struct Math {
            static let maxZoom: Double = 19.0
            static let minZoom: Double = 1.0
            static let metersPerDegreeLat: Double = 111_320.0
            static let earthCircumferenceMeters: Double = 156543.03392
        }
        
        struct Animation {
            static let smoothDuration: Float = 0.3
        }
                
        struct Icons {
            static let pinPointSize: CGFloat = 24
        }
    }
    
    // MARK: - UI Configuration
    struct UI {
        static let bottomSheetHeight: CGFloat = 300
        static let museumIconName = "building.columns.fill"
        static let cornerRadius: CGFloat = 12.0
    }
    
    // Typography settings
    struct Typography {
        static let headerFont = UIFont.systemFont(ofSize: 20, weight: .bold)
        static let buttonFont = UIFont.boldSystemFont(ofSize: 16)
        static let cellMainFont = UIFont.boldSystemFont(ofSize: 16)
        static let cellSecondaryFont = UIFont.systemFont(ofSize: 16)
    }
    
    // New nested struct for the Bottom Sheet
    struct BottomSheet {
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
    
    // New Detail Screen Constants
    struct Detail {
        static let topOffset: CGFloat = 16
        static let verticalSpacing: CGFloat = 8
        static let horizontalInset: CGFloat = 16
        
        static let titleFont = UIFont.preferredFont(forTextStyle: .title2)
        static let subtitleFont = UIFont.preferredFont(forTextStyle: .subheadline)
    }
    
    // MARK: - External Services
    struct Keys {
        static let yandexMapsAPI = "e65e3f4c-a3b3-4b08-89ad-603ab8fdc5dc"
    }
    
    struct MockData {
        static let mockDelayMs: Int = 200
        
        static let museums: [MockMapItem] = [
            MockMapItem(id: 1, lat: 59.940006, lng: 30.313497, name: "State Hermitage Museum"),
            MockMapItem(id: 2, lat: 59.939832, lng: 30.314560, name: "Winter Palace (Hermitage Complex)"),
            MockMapItem(id: 3, lat: 59.954111, lng: 30.355391, name: "Russian Museum"),
            MockMapItem(id: 4, lat: 59.949463, lng: 30.316232, name: "Peter and Paul Fortress Museum"),
            MockMapItem(id: 5, lat: 59.932784, lng: 30.343044, name: "Fabergé Museum")
        ]
    }
}
