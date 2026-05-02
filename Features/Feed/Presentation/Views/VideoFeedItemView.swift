import SwiftUI
import AVFoundation

struct VideoFeedItemView: View {

    let video: Video
    let isVisible: Bool
    let playerPool: VideoPlayerPool
    let onLikeTap: () -> Void
    let onUsernameTap: () -> Void

    // MARK: - Local State

    @State private var player: AVPlayer?
    @State private var isBuffering  = true
    @State private var hasError     = false
    @State private var isPaused     = false
    @State private var showPlayIcon = false

    // MARK: - Body

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black

                // Video layer
                if let player {
                    VideoPlayerView(player: player)
                        .ignoresSafeArea()
                        .onTapGesture { handleTap() }
                }

                // Gradient scrim
                LinearGradient(
                    colors: [.clear, .clear, .black.opacity(0.75)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)

                // Buffering indicator
                if isBuffering && !hasError {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(1.5)
                }

                // Pause indicator
                if isPaused && !isBuffering && !hasError {
                    Image(systemName: "play.circle.fill")
                        .resizable()
                        .frame(width: 72, height: 72)
                        .foregroundStyle(.white.opacity(0.8))
                        .onTapGesture {
                            player?.play()
                            isPaused = false
                        }
                }

                // Error state
                if hasError {
                    errorOverlay
                }

                // Right-side action buttons
                HStack {
                    Spacer()
                    VStack(spacing: 24) {
                        Spacer()
                        actionSidebar
                    }
                    .padding(.bottom, 100)
                    .padding(.trailing, 12)
                }

                // Bottom info overlay
                VStack {
                    Spacer()
                    bottomOverlay
                        .padding(.bottom, 90)
                        .padding(.leading, 16)
                        .padding(.trailing, 90)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
        .onAppear   { setupPlayer() }
        .onDisappear { tearDownPlayer() }
        .onChange(of: isVisible) { handleVisibilityChange($0) }
    }

    // MARK: - Subviews

    @ViewBuilder
    private var errorOverlay: some View {
        ZStack {
            Color.black.opacity(0.7)
            VStack(spacing: 16) {
                Image(systemName: "wifi.slash")
                    .font(.system(size: 48))
                    .foregroundStyle(.white)
                Text("Failed to load video")
                    .foregroundStyle(.white)
                    .font(.body)
                Button("Retry") {
                    hasError = false
                    isBuffering = true
                    retryPlayback()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .ignoresSafeArea()
    }

    @ViewBuilder
    private var actionSidebar: some View {
        // Avatar
        AsyncImage(url: URL(string: "https://i.pravatar.cc/150?u=\(video.creator.id)")) { img in
            img.resizable().scaledToFill()
        } placeholder: {
            Circle().fill(.gray)
        }
        .frame(width: 48, height: 48)
        .clipShape(Circle())
        .overlay(Circle().stroke(.white, lineWidth: 1.5))
        .onTapGesture { onUsernameTap() }

        // Like
        VStack(spacing: 4) {
            LikeButton(isLiked: video.isLiked, onTap: onLikeTap)
            Text(formatCount(video.likeCount))
                .foregroundStyle(.white)
                .font(.caption)
                .fontWeight(.medium)
        }

        // Comment (non-functional)
        ActionIconButton(systemName: "message.fill", label: "Comments") {}

        // Share (non-functional)
        ActionIconButton(systemName: "arrowshape.turn.up.right.fill", label: "Share") {}
    }

    @ViewBuilder
    private var bottomOverlay: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button(action: onUsernameTap) {
                Text(video.creator.username)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
            }
            Text("Pexels video • \(video.duration)s")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.85))
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Player Lifecycle

    private func setupPlayer() {
        let p = playerPool.player(for: video.id, url: video.videoURL)
        // Loop
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: p.currentItem,
            queue: .main
        ) { _ in p.seek(to: .zero); if isVisible { p.play() } }

        observePlayerStatus(p)
        player = p
        if isVisible { p.play() }
    }

    private func tearDownPlayer() {
        NotificationCenter.default.removeObserver(self)
        playerPool.release(videoId: video.id)
        player = nil
        isBuffering = true
        hasError    = false
        isPaused    = false
    }

    private func handleVisibilityChange(_ visible: Bool) {
        if visible {
            player?.play()
            isPaused = false
        } else {
            player?.pause()
        }
    }

    private func handleTap() {
        guard let player else { return }
        if player.rate > 0 {
            player.pause()
            isPaused = true
        } else {
            player.play()
            isPaused = false
        }
    }

    private func retryPlayback() {
        guard let player else { return }
        let item = AVPlayerItem(url: video.videoURL)
        player.replaceCurrentItem(with: item)
        observePlayerStatus(player)
        if isVisible { player.play() }
    }

    private func observePlayerStatus(_ player: AVPlayer) {
        // Poll status via a periodic time observer — avoids KVO complexity in SwiftUI
        player.publisher(for: \.timeControlStatus)
            .receive(on: DispatchQueue.main)
            .sink { status in
                switch status {
                case .waitingToPlayAtSpecifiedRate: isBuffering = true
                case .playing:                      isBuffering = false; hasError = false
                case .paused:                       isBuffering = false
                @unknown default:                   break
                }
            }
            .store(in: &cancellables)

        player.publisher(for: \.currentItem?.status)
            .receive(on: DispatchQueue.main)
            .sink { status in
                if status == .failed { hasError = true; isBuffering = false }
            }
            .store(in: &cancellables)
    }

    // MARK: - Helpers

    @State private var cancellables = Set<AnyCancellable>()

    private func formatCount(_ count: Int) -> String {
        switch count {
        case 1_000_000...: return String(format: "%.1fM", Double(count) / 1_000_000)
        case 1_000...:     return String(format: "%.1fK", Double(count) / 1_000)
        default:           return "\(count)"
        }
    }
}

// MARK: - Like Button

private struct LikeButton: View {
    let isLiked: Bool
    let onTap: () -> Void
    @State private var scale: CGFloat = 1.0

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { scale = 1.3 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { scale = 1.0 }
            }
            onTap()
        }) {
            Image(systemName: isLiked ? "heart.fill" : "heart")
                .resizable()
                .frame(width: 32, height: 30)
                .foregroundStyle(isLiked ? Color(red: 1, green: 0.23, blue: 0.36) : .white)
        }
        .scaleEffect(scale)
    }
}

// MARK: - Generic icon action button

private struct ActionIconButton: View {
    let systemName: String
    let label: String
    let action: () -> Void

    var body: some View {
        VStack(spacing: 4) {
            Button(action: action) {
                Image(systemName: systemName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 28, height: 28)
                    .foregroundStyle(.white)
            }
            Text(label)
                .foregroundStyle(.white)
                .font(.system(size: 11))
        }
    }
}

// MARK: - Combine import

import Combine
