import Foundation
import Combine

@MainActor
final class FeedViewModel: ObservableObject {

    // MARK: - Published State

    @Published private(set) var uiState: FeedUiState = .loading
    @Published private(set) var currentIndex: Int = 0

    // MARK: - Dependencies

    private let getVideosUseCase: GetVideosUseCase
    private let toggleLikeUseCase: ToggleLikeUseCase

    // MARK: - Init

    init(getVideosUseCase: GetVideosUseCase, toggleLikeUseCase: ToggleLikeUseCase) {
        self.getVideosUseCase  = getVideosUseCase
        self.toggleLikeUseCase = toggleLikeUseCase
        Task { await loadVideos() }
    }

    // MARK: - Intents

    func loadVideos() async {
        uiState = .loading
        do {
            let videos = try await getVideosUseCase.execute(totalCount: 200)
            uiState = .success(videos: videos, currentIndex: 0)
        } catch {
            uiState = .error(message: error.localizedDescription)
        }
    }

    func onVideoVisible(at index: Int) {
        currentIndex = index
        if case .success(let videos, _) = uiState {
            uiState = .success(videos: videos, currentIndex: index)
        }
    }

    func toggleLike(videoId: Int) {
        guard case .success(var videos, let index) = uiState,
              let videoIndex = videos.firstIndex(where: { $0.id == videoId }) else { return }

        let originalVideo = videos[videoIndex]

        // Optimistic update
        videos[videoIndex].isLiked   = !originalVideo.isLiked
        videos[videoIndex].likeCount = originalVideo.isLiked
            ? max(0, originalVideo.likeCount - 1)
            : originalVideo.likeCount + 1
        uiState = .success(videos: videos, currentIndex: index)

        // Persist
        Task {
            do {
                let result = try await toggleLikeUseCase.execute(
                    videoId: videoId,
                    currentCount: originalVideo.likeCount
                )
                // Sync confirmed server state
                if case .success(var latestVideos, let latestIndex) = uiState,
                   let idx = latestVideos.firstIndex(where: { $0.id == videoId }) {
                    latestVideos[idx].isLiked   = result.isLiked
                    latestVideos[idx].likeCount = result.count
                    uiState = .success(videos: latestVideos, currentIndex: latestIndex)
                }
            } catch {
                // Revert optimistic update
                if case .success(var latestVideos, let latestIndex) = uiState,
                   let idx = latestVideos.firstIndex(where: { $0.id == videoId }) {
                    latestVideos[idx] = originalVideo
                    uiState = .success(videos: latestVideos, currentIndex: latestIndex)
                }
            }
        }
    }

    // MARK: - Helpers

    var videos: [Video] {
        if case .success(let v, _) = uiState { return v }
        return []
    }
}
