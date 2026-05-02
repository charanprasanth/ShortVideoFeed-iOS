import AVFoundation
import Foundation

/// Maintains a bounded pool of `AVPlayer` instances.
///
/// Instead of creating a new player per video cell (expensive) or keeping
/// 200 players alive (memory bomb), we reuse a fixed pool of 3 players.
/// When a video scrolls into view it gets a player from the pool.
/// When it scrolls out the player is paused, its item replaced with nil,
/// and returned to the pool.
final class VideoPlayerPool {

    // MARK: - Configuration

    private let maxPoolSize: Int

    // MARK: - State

    private var availablePlayers: [AVPlayer]
    private var assignedPlayers: [Int: AVPlayer]   // videoId → player

    // MARK: - Init

    init(maxPoolSize: Int = 3) {
        self.maxPoolSize       = maxPoolSize
        self.availablePlayers  = (0..<maxPoolSize).map { _ in AVPlayer() }
        self.assignedPlayers   = [:]
    }

    // MARK: - Public API

    /// Returns (or creates) a player ready to play `url` for `videoId`.
    func player(for videoId: Int, url: URL) -> AVPlayer {
        // Already assigned
        if let existing = assignedPlayers[videoId] {
            return existing
        }

        let player: AVPlayer

        if let pooled = availablePlayers.popLast() {
            player = pooled
        } else {
            // Evict oldest assignment
            if let (evictId, evicted) = assignedPlayers.first {
                evicted.pause()
                evicted.replaceCurrentItem(with: nil)
                assignedPlayers.removeValue(forKey: evictId)
                player = evicted
            } else {
                player = AVPlayer()
            }
        }

        let item = AVPlayerItem(url: url)
        player.replaceCurrentItem(with: item)
        assignedPlayers[videoId] = player
        return player
    }

    /// Returns a player to the pool when its video scrolls out of view.
    func release(videoId: Int) {
        guard let player = assignedPlayers.removeValue(forKey: videoId) else { return }
        player.pause()
        player.replaceCurrentItem(with: nil)
        if availablePlayers.count < maxPoolSize {
            availablePlayers.append(player)
        }
    }

    /// Pause all active players (e.g. app backgrounded).
    func pauseAll() {
        assignedPlayers.values.forEach { $0.pause() }
    }

    /// Release everything — call from scene/app lifecycle deinit.
    func releaseAll() {
        assignedPlayers.values.forEach {
            $0.pause()
            $0.replaceCurrentItem(with: nil)
        }
        assignedPlayers.removeAll()
        availablePlayers.removeAll()
    }
}
