//
//  PostDetailDeeplinkFlow.swift
//  MySwiftUIProject
//
//  Created by raditsan on 02/09/26.
//

import Foundation

/// Flow untuk fetch Post Detail dari Deeplink
@MainActor
public final class PostDetailDeeplinkFlow: DeeplinkFlow {
    private let postId: Int
    @Injected(\.fetchPostDetailUseCase) private var fetchPostDetailUseCase

    public init(postId: Int) {
        self.postId = postId
    }

    public func execute(router: AppRouter, update: @escaping DeeplinkFlowUpdate) async {
        update(.setLoading(true, message: "Memuat detail postingan #\(postId)..."))
        update(.setError(nil))

        do {
            let post = try await fetchPostDetailUseCase.execute(id: postId)
            update(.setLoading(false, message: nil))
            await router.dismissModalAsync(animated: false)
            router.navigate(to: .postDetail(post))
        } catch {
            update(.setLoading(false, message: nil))
            update(.setError(error.localizedDescription))
        }
    }
}
