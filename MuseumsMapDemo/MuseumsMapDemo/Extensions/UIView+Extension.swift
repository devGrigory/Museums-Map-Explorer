//
//  UIView+Extension.swift
//  MuseumsMapDemo
//
//  Created by Grigory G. on 21.11.24.
//

import UIKit

// MARK: - UIView Helpers
extension UIView {
    
    func addSubviews(_ views: UIView...) {
        views.forEach { addSubview($0) }
    }
}
