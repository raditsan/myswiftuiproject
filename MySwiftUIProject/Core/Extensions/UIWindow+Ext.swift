//
//  UIWindow+Ext.swift
//  MySwiftUIProject
//
//  Created by raditsan on 17/07/26.
//

import UIKit

extension UIWindow {
    open override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        super.motionEnded(motion, with: event)
        guard motion == .motionShake else { return }
        NotificationCenter.default.post(
            name: .deviceShake,
            object: nil
        )
    }
}

