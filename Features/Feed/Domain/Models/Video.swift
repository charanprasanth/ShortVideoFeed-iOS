import Foundation

// MARK: - Video (Domain Model)

struct Video: Identifiable, Equatable {
    let id: Int
    let videoURL: URL
    let thumbnailURL: URL
    let duration: Int
    let width: Int
    let height: Int
    let creator: Creator
    var likeCount: Int
    var isLiked: Bool

    static func == (lhs: Video, rhs: Video) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Creator

struct Creator: Equatable {
    let id: Int
    let username: String
    let profileURL: URL?
}
