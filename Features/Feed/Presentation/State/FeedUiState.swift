import Foundation

enum FeedUiState {
    case loading
    case success(videos: [Video], currentIndex: Int)
    case error(message: String)
}
