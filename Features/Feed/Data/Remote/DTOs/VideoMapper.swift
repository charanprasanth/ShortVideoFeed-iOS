import Foundation

// MARK: - PexelsVideoDTO + Domain mapping

extension PexelsVideoDTO {

    /// Maps this DTO to a domain `Video`.
    /// Quality priority: hd > sd > any available mp4 > first file.
    func toDomain() -> Video? {
        let mp4Files = videoFiles.filter { $0.fileType == "video/mp4" }
        let sorted   = mp4Files.sorted { qualityRank($0.quality) > qualityRank($1.quality) }
        let chosen   = sorted.first ?? videoFiles.first

        guard let fileLink = chosen?.link, let videoURL = URL(string: fileLink) else {
            return nil
        }

        guard let thumbnailURL = URL(string: image) else { return nil }

        return Video(
            id:           id,
            videoURL:     videoURL,
            thumbnailURL: thumbnailURL,
            duration:     duration,
            width:        width,
            height:       height,
            creator: Creator(
                id:         user.id,
                username:   "@\(user.name.replacingOccurrences(of: " ", with: "_").lowercased())",
                profileURL: URL(string: user.url)
            ),
            likeCount: seedLikeCount(for: id),
            isLiked:   false
        )
    }

    private func qualityRank(_ quality: String) -> Int {
        switch quality.lowercased() {
        case "hd":  return 3
        case "sd":  return 2
        case "hls": return 1
        default:    return 0
        }
    }

    /// Deterministic seed so like counts are stable between runs
    private func seedLikeCount(for id: Int) -> Int {
        return (id % 9_000) + 100
    }
}
