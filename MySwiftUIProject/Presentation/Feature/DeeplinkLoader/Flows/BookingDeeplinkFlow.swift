//
//  BookingDeeplinkFlow.swift
//  MySwiftUIProject
//
//  Created by raditsan on 02/09/26.
//

import Foundation

/// Flow untuk verifikasi/fetch Booking dari Deeplink
@MainActor
public final class BookingDeeplinkFlow: DeeplinkFlow {
    private let bookingId: String

    public init(bookingId: String) {
        self.bookingId = bookingId
    }

    public func execute(router: AppRouter, update: @escaping DeeplinkFlowUpdate) async {
        update(.setLoading(true, message: "Memverifikasi booking #\(bookingId)..."))
        update(.setError(nil))

        // Simulasi async fetch / validation
        try? await Task.sleep(nanoseconds: 800_000_000)

        update(.setLoading(false, message: nil))
        router.navigate(to: BookingRoute.screen1)
    }
}
