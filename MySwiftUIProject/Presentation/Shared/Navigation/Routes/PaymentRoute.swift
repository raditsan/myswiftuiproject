//
//  PaymentRoute.swift
//  MySwiftUIProject
//
//  Created by raditsan on 14/07/26.
//

import SwiftUI

public enum PaymentRoute: AppRouteType {
    case screen1
    case screen2
    case screen3
    case screen4
    case screen5

    public var destination: AppRouteDestination {
        return .payment(paymentDestination)
    }

    public var paymentDestination: PaymentDestination {
        switch self {
        case .screen1: return .screen1
        case .screen2: return .screen2
        case .screen3: return .screen3
        case .screen4: return .screen4
        case .screen5: return .screen5
        }
    }

    @MainActor @ViewBuilder
    public func makeView(factory: AppViewFactory) -> some View {
        switch self {
        case .screen1:
            PaymentScreen1()
        case .screen2:
            PaymentScreen2()
        case .screen3:
            PaymentScreen3()
        case .screen4:
            PaymentScreen4()
        case .screen5:
            PaymentScreen5()
        }
    }
}
