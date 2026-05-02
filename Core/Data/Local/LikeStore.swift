import Foundation

/// Persists like state and counts using `UserDefaults`.
/// Thread-safe via a serial actor queue.
actor LikeStore {

    private let defaults: UserDefaults
    private let isLikedKey  = "likes_isLiked"
    private let countKey    = "likes_count"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // MARK: - Read

    func likeState(for videoId: Int) -> (isLiked: Bool, count: Int)? {
        guard let likedDict = defaults.dictionary(forKey: isLikedKey) as? [String: Bool],
              let countDict = defaults.dictionary(forKey: countKey) as? [String: Int] else {
            return nil
        }
        let key = String(videoId)
        guard let liked = likedDict[key], let count = countDict[key] else { return nil }
        return (liked, count)
    }

    // MARK: - Write

    func setLikeState(videoId: Int, isLiked: Bool, count: Int) {
        let key = String(videoId)

        var likedDict = (defaults.dictionary(forKey: isLikedKey) as? [String: Bool]) ?? [:]
        var countDict = (defaults.dictionary(forKey: countKey)    as? [String: Int])  ?? [:]

        likedDict[key] = isLiked
        countDict[key] = count

        defaults.set(likedDict, forKey: isLikedKey)
        defaults.set(countDict, forKey: countKey)
    }

    // MARK: - Aggregate

    func totalLikedCount() -> Int {
        guard let dict = defaults.dictionary(forKey: isLikedKey) as? [String: Bool] else {
            return 0
        }
        return dict.values.filter { $0 }.count
    }
}
