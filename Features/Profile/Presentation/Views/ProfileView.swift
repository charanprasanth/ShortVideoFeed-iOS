import SwiftUI

struct ProfileView: View {

    @EnvironmentObject private var deps: DependencyContainer
    @StateObject private var viewModel: ProfileViewModel
    @Environment(\.dismiss) private var dismiss

    init(username: String) {
        _viewModel = StateObject(wrappedValue: ProfileViewModel(
            username: username,
            getVideosUseCase: DependencyContainer.shared.getVideosUseCase
        ))
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            switch viewModel.uiState {
            case .loading:
                ProgressView().tint(.white).scaleEffect(1.5)

            case .success(let profile):
                profileContent(profile)

            case .error(let message):
                VStack(spacing: 16) {
                    Text(message).foregroundStyle(.gray).multilineTextAlignment(.center).padding()
                    Button("Retry") { Task { await viewModel.loadProfile() } }
                        .buttonStyle(.borderedProminent).tint(.pink)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(viewModel.username)
                    .font(.headline)
                    .foregroundStyle(.white)
            }
        }
        .toolbarBackground(Color.black, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }

    // MARK: - Profile Content

    @ViewBuilder
    private func profileContent(_ profile: UserProfile) -> some View {
        ScrollView {
            LazyVStack(spacing: 0, pinnedViews: []) {
                profileHeader(profile)
                Divider().background(.gray.opacity(0.3))
                videoGrid(profile.videos)
            }
        }
    }

    // MARK: - Header

    @ViewBuilder
    private func profileHeader(_ profile: UserProfile) -> some View {
        VStack(spacing: 12) {
            // Avatar
            AsyncImage(url: profile.avatarURL) { img in
                img.resizable().scaledToFill()
            } placeholder: {
                Circle().fill(.gray)
            }
            .frame(width: 96, height: 96)
            .clipShape(Circle())
            .overlay(Circle().stroke(.white, lineWidth: 2))

            // Username
            Text(profile.username)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(.white)

            // Bio
            Text(profile.bio)
                .font(.subheadline)
                .foregroundStyle(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            // Stats
            HStack(spacing: 0) {
                statItem(label: "Videos",    count: profile.videoCount)
                Divider().frame(height: 32).background(.gray.opacity(0.4))
                statItem(label: "Followers", count: profile.followers)
                Divider().frame(height: 32).background(.gray.opacity(0.4))
                statItem(label: "Following", count: profile.following)
                Divider().frame(height: 32).background(.gray.opacity(0.4))
                statItem(label: "Likes",     count: profile.totalLikes)
            }
            .padding(.vertical, 8)
        }
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func statItem(label: String, count: Int) -> some View {
        VStack(spacing: 4) {
            Text(formatCount(count))
                .font(.headline)
                .fontWeight(.bold)
                .foregroundStyle(.white)
            Text(label)
                .font(.caption)
                .foregroundStyle(.gray)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Video Grid

    @ViewBuilder
    private func videoGrid(_ videos: [Video]) -> some View {
        let columns = [
            GridItem(.flexible(), spacing: 2),
            GridItem(.flexible(), spacing: 2),
            GridItem(.flexible(), spacing: 2)
        ]

        LazyVGrid(columns: columns, spacing: 2) {
            ForEach(videos) { video in
                NavigationLink(destination: FeedView()) {
                    VideoThumbnailCell(video: video)
                }
            }
        }
        .padding(.top, 2)
    }

    // MARK: - Helpers

    private func formatCount(_ count: Int) -> String {
        switch count {
        case 1_000_000...: return String(format: "%.1fM", Double(count) / 1_000_000)
        case 1_000...:     return String(format: "%.1fK", Double(count) / 1_000)
        default:           return "\(count)"
        }
    }
}

// MARK: - Thumbnail Cell

private struct VideoThumbnailCell: View {

    let video: Video

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottomLeading) {
                AsyncImage(url: video.thumbnailURL) { img in
                    img.resizable().scaledToFill()
                } placeholder: {
                    Rectangle().fill(Color(white: 0.15))
                        .overlay(ProgressView().tint(.gray))
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .clipped()

                // Duration badge
                Label("\(video.duration)s", systemImage: "play.fill")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 3)
                    .background(.black.opacity(0.55))
                    .cornerRadius(4)
                    .padding(5)
            }
        }
        .aspectRatio(9.0/16.0, contentMode: .fit)
    }
}
