import Foundation
import SwiftUI

enum AppConfig {
    static let appName = "DermatoMaroc"
    static let tagline = "Dermatologie Clinique"
    static let homeURL = URL(string: "https://dermatomaroc.com")!

    /// Hosts that stay inside the in-app WKWebView.
    /// Links to external hosts open in Safari when tapped by the user.
    static let allowedHosts: Set<String> = [
        "dermatomaroc.com",
        "www.dermatomaroc.com"
    ]

    /// Appended to Safari's default User-Agent so mobile layouts work reliably.
    static let userAgentSuffix = "DermatoMarocApp/1.0"

    /// Request timeout in seconds.
    static let requestTimeout: TimeInterval = 30

    /// Brand colors used in native loading, progress bar, and error screens.
    static let brandPrimary = Color(red: 0.05, green: 0.45, blue: 0.56)   // Clinical teal-blue
    static let brandSecondary = Color(red: 0.09, green: 0.62, blue: 0.70)

    static func isInternalHost(_ url: URL) -> Bool {
        guard let host = url.host?.lowercased() else { return false }
        if allowedHosts.contains(host) {
            return true
        }
        return allowedHosts.contains { allowed in
            host.hasSuffix(".\(allowed)")
        }
    }
}
