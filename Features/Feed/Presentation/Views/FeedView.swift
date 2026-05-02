import SwiftUI

struct FeedView: View {

    @EnvironmentObject private var deps: DependencyContainer
    @StateObject private var viewModel: FeedViewModel
    @State private var currentIndex: Int = 0

    init(viewModel: FeedViewModel? = nil) {
        // Allow injection for previews/tests; use env deps otherwise
        _viewModel = StateObject(wrappedValue: viewModel ?? FeedViewModel(
            getVideosUseCase:  DependencyContainer.shared.getVideosUseCase,
            toggleLikeUseCase: DependencyContainer.shared.toggleLikeUseCase
        ))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                switch viewModel.uiState {
                case .loading:
                    loadingView

                case .success(let videos, let idx):
                    if videos.isEmpty {
                        emptyView
                    } else {
                        feedPager(videos: videos, visibleIndex: idx)
                    }

                case .error(let message):
                    ErrorView(message: message) {
                        Task { await viewModel.loadVideos() }
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }

    // MARK: - Subviews

    @ViewBuilder
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .tint(.white)
                .scaleEffect(2)
            Text("Loading videos…")
                .foregroundStyle(.white.opacity(0.6))
                .font(.subheadline)
        }
    }

    @ViewBuilder
    private var emptyView: some View {
        Text("No videos found")
            .foregroundStyle(.white)
            .font(.headline)
    }

    @ViewBuilder
    private func feedPager(videos: [Video], visibleIndex: Int) -> some View {
        // TabView with .page style gives us free vertical paging with momentum
        TabView(selection: $currentIndex) {
            ForEach(Array(videos.enumerated()), id: \.element.id) { idx, video in
                NavigationLink(
                    destination: ProfileView(username: video.creator.username)
                        .navigationBarBackButtonHidden(false),
                    tag: video.id,
                    selection: .constant(nil as Int?)
                ) { EmptyView() }

                VideoFeedItemView(
                    video: video,
                    isVisible: currentIndex == idx,
                    playerPool: deps.playerPool,
                    onLikeTap: { viewModel.toggleLike(videoId: video.id) },
                    onUsernameTap: { navigateToProfile(username: video.creator.username) }
                )
                .ignoresSafeArea()
                .tag(idx)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea()
        .onChange(of: currentIndex) { newIndex in
            viewModel.onVideoVisible(at: newIndex)
        }
    }

    // MARK: - Navigation

    @State private var navigateToProfileUsername: String?
    @State private var showProfile = false

    private func navigateToProfile(username: String) {
        navigateToProfileUsername = username
        showProfile = true
    }
}

// MARK: - Error view

private struct ErrorView: View {
    let message: String
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "wifi.slash")
                .font(.system(size: 56))
                .foregroundStyle(.gray)
            Text("Something went wrong")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
            Text(message)
                .font(.body)
                .foregroundStyle(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button("Try Again", action: onRetry)
                .buttonStyle(.borderedProminent)
                .tint(.pink)
        }
    }
}
