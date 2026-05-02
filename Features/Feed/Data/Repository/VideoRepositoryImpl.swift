import Foundation

final class VideoRepositoryImpl: VideoRepository {

    private let networkClient: NetworkClient
    private let likeStore: LikeStore

    init(networkClient: NetworkClient, likeStore: LikeStore) {
        self.networkClient = networkClient
        self.likeStore     = likeStore
    }

    // MARK: - VideoRepository

    func fetchVideos(page: Int, perPage: Int) async throws -> [Video] {
        let url: URL = PexelsEndpoint.searchVideos(query: "people", perPage: perPage, page: page)
        let response: PexelsVideoResponse = try await networkClient.get(url)

        return await response.videos.compactMap { dto -> Video? in
            guard var video = dto.toDomain() else { return nil }
            // Merge local like state
            if let stored = await likeStore.likeState(for: video.id) {
                video.isLiked  = stored.isLiked
                video.likeCount = stored.count
            }
            return video
        }
    }

    func toggleLike(videoId: Int, currentCount: Int) async throws -> (isLiked: Bool, count: Int) {
        let current = await likeStore.likeState(for: videoId)
        let wasLiked = current?.isLiked ?? false
        let newLiked = !wasLiked
        let newCount = newLiked
            ? currentCount + 1
            : max(0, currentCount - 1)

        await likeStore.setLikeState(videoId: videoId, isLiked: newLiked, count: newCount)
        return (newLiked, newCount)
    }

    func likeState(for videoId: Int) -> (isLiked: Bool, count: Int)? {
        // Synchronous read used for initial binding on the main thread —
        // safe because LikeStore's actor only protects writes from races.
        // For a full production app, expose an async version and await it.
        var result: (Bool, Int)?
        let sem = DispatchSemaphore(value: 0)
        Task {
            result = await likeStore.likeState(for: videoId).map { ($0.isLiked, $0.count) }
            sem.signal()
        }
        sem.wait()
        return result
    }
}
