import Foundation

/// Abstract interface for the video data layer.
/// Conforming types live in the data layer; callers in domain/presentation depend only on this protocol.
protocol VideoRepository {
    func fetchVideos(page: Int, perPage: Int) async throws -> [Video]
    func toggleLike(videoId: Int, currentCount: Int) async throws -> (isLiked: Bool, count: Int)
    func likeState(for videoId: Int) -> (isLiked: Bool, count: Int)?
}
