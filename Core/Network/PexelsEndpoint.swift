import Foundation

/// Builds typed Pexels API URLs.
enum PexelsEndpoint {

    static func searchVideos(query: String, perPage: Int, page: Int) -> URL {
        var components = URLComponents(url: AppConfig.pexelsBaseURL, resolvingAgainstBaseURL: false)!
        components.path = "/videos/search"
        components.queryItems = [
            .init(name: "query",    value: query),
            .init(name: "per_page", value: String(perPage)),
            .init(name: "page",     value: String(page)),
        ]
        return components.url!
    }
}
