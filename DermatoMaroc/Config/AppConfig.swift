import Foundation
import SwiftUI

enum AppConfig {
    static let appName = "DermatoMaroc"
    static let tagline = "Dermatologie clinique"
    static let homeURL = URL(string: "https://dermatomaroc.com/")!
    static let imageBankURL = URL(string: "https://dermatomaroc.com/101-2/")!
    static let clinicalCasesURL = URL(string: "https://dermatomaroc.com/category/cas_cliniques/")!
    static let dermatologyURL = URL(string: "https://dermatomaroc.com/dermatologie/")!
    static let topographicURL = URL(string: "https://dermatomaroc.com/category/dermatologie_topographique/")!
    static let aboutURL = URL(string: "https://dermatomaroc.com/pourquoi-dermatomaroc/")!
    static let apiBaseURL = URL(string: "https://dermatomaroc.com/wp-json/wp/v2/")!

    /// Hosts that stay inside the in-app WKWebView.
    static let allowedHosts: Set<String> = ["dermatomaroc.com", "www.dermatomaroc.com"]
    static let userAgentSuffix = "DermatoMarocApp/2.0"
    static let requestTimeout: TimeInterval = 25

    static let brandPrimary = Color(red: 0.035, green: 0.39, blue: 0.43)
    static let brandSecondary = Color(red: 0.10, green: 0.61, blue: 0.62)
    static let brandDeep = Color(red: 0.035, green: 0.19, blue: 0.24)
    static let brandAccent = Color(red: 0.83, green: 0.69, blue: 0.43)
    static let softBackground = Color(red: 0.95, green: 0.97, blue: 0.97)

    static func searchURL(for query: String) -> URL {
        var components = URLComponents(url: homeURL, resolvingAgainstBaseURL: false)!
        components.queryItems = [URLQueryItem(name: "s", value: query)]
        return components.url ?? homeURL
    }

    static func isInternalHost(_ url: URL) -> Bool {
        guard let host = url.host?.lowercased() else { return false }
        return allowedHosts.contains(host) || allowedHosts.contains { host.hasSuffix(".\($0)") }
    }
}
