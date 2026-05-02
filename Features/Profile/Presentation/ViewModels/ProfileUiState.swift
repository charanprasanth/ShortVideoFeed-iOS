import Foundation

enum ProfileUiState {
    case loading
    case success(UserProfile)
    case error(String)
}
