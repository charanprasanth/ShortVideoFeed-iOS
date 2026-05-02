import Foundation

// MARK: - Response

struct PexelsVideoResponse: Decodable {
    let page: Int
    let perPage: Int
    let totalResults: Int
    let videos: [PexelsVideoDTO]
    let nextPage: String?
    let prevPage: String?
    let url: String?
}

// MARK: - Video

struct PexelsVideoDTO: Decodable {
    let id: Int
    let width: Int
    let height: Int
    let url: String
    let image: String
    let duration: Int
    let user: PexelsUserDTO
    let videoFiles: [PexelsVideoFileDTO]
    let videoPictures: [PexelsVideoPictureDTO]
}

// MARK: - User

struct PexelsUserDTO: Decodable {
    let id: Int
    let name: String
    let url: String
}

// MARK: - Video File

struct PexelsVideoFileDTO: Decodable {
    let id: Int
    let quality: String
    let fileType: String
    let width: Int?
    let height: Int?
    let fps: Double?
    let link: String
}

// MARK: - Video Picture

struct PexelsVideoPictureDTO: Decodable {
    let id: Int
    let picture: String
    let nr: Int
}
