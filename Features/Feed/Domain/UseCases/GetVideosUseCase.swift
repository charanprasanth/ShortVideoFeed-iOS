import Foundation

/// Fetches up to `totalCount` videos by paginating through the Pexels API.
/// Pexels caps per_page at 80, so multiple requests are made as needed.
final class GetVideosUseCase {

    private let repository: VideoRepository

    init(repository: VideoRepository) {
        self.repository = repository
    }

    func execute(totalCount: Int = 200) async throws -> [Video] {
        let perPage = 80
        let pages   = Int(ceil(Double(totalCount) / Double(perPage)))
        var all     = [Video]()

        for page in 1...pages {
            let remaining = totalCount - all.count
            let count     = min(perPage, remaining)
            do {
                let batch = try await repository.fetchVideos(page: page, perPage: count)
                all.append(contentsOf: batch)
                if all.count >= totalCount { break }
            } catch {
                // If we already have videos from earlier pages, return partial results
                if !all.isEmpty { break }
                throw error
            }
        }
        return all
    }
}
