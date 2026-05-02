import Foundation

/// Central place for build-time configuration.
/// In a production project the API key would come from a .xcconfig / Secrets.swift
/// that is git-ignored. Replace the placeholder string before running.
enum AppConfig {
    static let pexelsAPIKey: String = {
        // Read from Info.plist if you add a PEXELS_API_KEY entry there,
        // otherwise fall back to the hard-coded placeholder.
        if let key = Bundle.main.object(forInfoDictionaryKey: "PEXELS_API_KEY") as? String,
           !key.isEmpty, key != "$(PEXELS_API_KEY)" {
            return key
        }
        return "YOUR_PEXELS_API_KEY_HERE"   // ← replace before running
    }()

    static let pexelsBaseURL = URL(string: "https://api.pexels.com")!
}
