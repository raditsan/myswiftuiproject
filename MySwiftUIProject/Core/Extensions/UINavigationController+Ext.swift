//
//  UINavigationController+Ext.swift
//  MySwiftUIProject
//
//  Created by raditsan on 20/07/26.
//

import UIKit

// MARK: - UINavigationController Extension for Swipe Back

extension UINavigationController: @retroactive UIGestureRecognizerDelegate {
    override open func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }

    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return viewControllers.count > 1
    }
}
