import Foundation

struct UserProfile {
    let id: Int
    let username: String
    let bio: String
    let avatarURL: URL?
    let videoCount: Int
    let totalLikes: Int
    let followers: Int
    let following: Int
    let videos: [Video]
}
