import Foundation

@MainActor
final class ProfileViewModel: ObservableObject {

    @Published private(set) var uiState: ProfileUiState = .loading

    private let getVideosUseCase: GetVideosUseCase
    let username: String

    init(username: String, getVideosUseCase: GetVideosUseCase) {
        self.username         = username
        self.getVideosUseCase = getVideosUseCase
        Task { await loadProfile() }
    }

    func loadProfile() async {
        uiState = .loading
        do {
            let videos = try await getVideosUseCase.execute(totalCount: 80)
            let profileVideos = Array(videos.shuffled().prefix(24))
            let totalLikes    = profileVideos.reduce(0) { $0 + $1.likeCount }

            let profile = UserProfile(
                id:         1,
                username:   username.isEmpty ? "@shortvideo_user" : username,
                bio:        "Short video creator 🎬 | Sharing moments that matter",
                avatarURL:  URL(string: "https://i.pravatar.cc/300?u=profile_user_1"),
                videoCount: profileVideos.count,
                totalLikes: totalLikes,
                followers:  12_400,
                following:  342,
                videos:     profileVideos
            )
            uiState = .success(profile)
        } catch {
            uiState = .error(error.localizedDescription)
        }
    }
}
