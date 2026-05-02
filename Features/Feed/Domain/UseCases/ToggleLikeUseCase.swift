import Foundation

final class ToggleLikeUseCase {

    private let repository: VideoRepository

    init(repository: VideoRepository) {
        self.repository = repository
    }

    func execute(videoId: Int, currentCount: Int) async throws -> (isLiked: Bool, count: Int) {
        try await repository.toggleLike(videoId: videoId, currentCount: currentCount)
    }
}
