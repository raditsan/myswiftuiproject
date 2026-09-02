//
//  DeeplinkFlowFactory.swift
//  MySwiftUIProject
//
//  Created by raditsan on 02/09/26.
//

import Foundation

public enum DeeplinkFlowFactory {
    @MainActor
    public static func makeFlow(for entryPoint: DeeplinkEntryPoint) -> any DeeplinkFlow {
        switch entryPoint {
        case .general:
            return DefaultDeeplinkFlow()
        case .post(let id):
            return PostDetailDeeplinkFlow(postId: id)
        case .booking(let id):
            return BookingDeeplinkFlow(bookingId: id)
        case .custom:
            return DefaultDeeplinkFlow()
        }
    }
}
