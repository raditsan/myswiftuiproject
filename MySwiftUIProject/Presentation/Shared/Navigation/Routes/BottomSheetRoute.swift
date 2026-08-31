//
//  BottomSheetRoute.swift
//  MySwiftUIProject
//
//  Created by raditsan on 31/08/26.
//

import SwiftUI

public enum BottomSheetRoute: AppRouteType {
    case sheet1

    public var destination: AppRouteDestination {
        return .bottomSheet(sheetDestination)
    }

    public var sheetDestination: BottomSheetDestination {
        switch self {
        case .sheet1: return .sheet1
        }
    }

    @MainActor @ViewBuilder
    public func makeView() -> some View {
        switch self {
        case .sheet1:
            Sheet1View()
        }
    }
}
