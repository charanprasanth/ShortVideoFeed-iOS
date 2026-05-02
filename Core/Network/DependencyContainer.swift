import Foundation

/// Manual dependency injection container — singleton that wires the entire object graph.
/// Avoids third-party DI frameworks while keeping dependencies explicit and testable.
final class DependencyContainer: ObservableObject {

    static let shared = DependencyContainer()

    // MARK: - Core

    let networkClient: NetworkClient
    let likeStore: LikeStore
    let playerPool: VideoPlayerPool

    // MARK: - Repositories

    let videoRepository: VideoRepository

    // MARK: - Use Cases

    let getVideosUseCase: GetVideosUseCase
    let toggleLikeUseCase: ToggleLikeUseCase

    // MARK: - Init

    private init() {
        // Core
        networkClient = NetworkClient(apiKey: AppConfig.pexelsAPIKey)
        likeStore     = LikeStore()
        playerPool    = VideoPlayerPool()

        // Repository (concrete impl satisfies protocol)
        let repo = VideoRepositoryImpl(
            networkClient: networkClient,
            likeStore: likeStore
        )
        videoRepository = repo

        // Use cases
        getVideosUseCase  = GetVideosUseCase(repository: repo)
        toggleLikeUseCase = ToggleLikeUseCase(repository: repo)
    }
}
