import Combine
import Foundation

struct WordPressText: Decodable {
    let rendered: String

    var plainText: String {
        var value = rendered
        if let regex = try? NSRegularExpression(pattern: "<[^>]+>", options: []) {
            value = regex.stringByReplacingMatches(
                in: value,
                range: NSRange(value.startIndex..., in: value),
                withTemplate: " "
            )
        }

        let replacements: [(String, String)] = [
            ("&nbsp;", " "), ("&#160;", " "), ("&amp;", "&"),
            ("&quot;", "\""), ("&#039;", "'"), ("&rsquo;", "’"),
            ("&lsquo;", "‘"), ("&rdquo;", "”"), ("&ldquo;", "“"),
            ("&hellip;", "…"), ("&ndash;", "–"), ("&mdash;", "—"),
            ("&#8217;", "’"), ("&#8211;", "–"), ("&#8212;", "—"),
            ("&#038;", "&"), ("&lt;", "<"), ("&gt;", ">")
        ]
        for (target, replacement) in replacements {
            value = value.replacingOccurrences(of: target, with: replacement)
        }
        return value.components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

struct WordPressFeaturedMedia: Decodable {
    let sourceURL: String?
    let altText: String?

    enum CodingKeys: String, CodingKey {
        case sourceURL = "source_url"
        case altText = "alt_text"
    }
}

struct WordPressEmbedded: Decodable {
    let featuredMedia: [WordPressFeaturedMedia]?

    enum CodingKeys: String, CodingKey {
        case featuredMedia = "wp:featuredmedia"
    }
}

struct WordPressPost: Decodable, Identifiable {
    let id: Int
    let date: String?
    let link: String
    let title: WordPressText
    let excerpt: WordPressText
    let embedded: WordPressEmbedded?

    enum CodingKeys: String, CodingKey {
        case id, date, link, title, excerpt
        case embedded = "_embedded"
    }

    var plainTitle: String { title.plainText }
    var plainExcerpt: String { excerpt.plainText }
    var imageURL: URL? {
        guard let rawURL = embedded?.featuredMedia?.first?.sourceURL else { return nil }
        return URL(string: rawURL)
    }

    var savedRepresentation: SavedArticle {
        SavedArticle(
            id: String(id),
            title: plainTitle,
            excerpt: plainExcerpt,
            url: link,
            imageURL: imageURL?.absoluteString,
            date: date
        )
    }
}

struct SavedArticle: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let excerpt: String
    let url: String
    let imageURL: String?
    let date: String?
}

enum WordPressServiceError: LocalizedError {
    case invalidURL
    case invalidResponse
    case serverStatus(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The content address is invalid."
        case .invalidResponse:
            return "The website returned content that could not be read."
        case .serverStatus(let code):
            return "The website returned an error (\(code))."
        }
    }
}

enum WordPressService {
    static func fetchPosts(search: String? = nil, limit: Int = 12) async throws -> [WordPressPost] {
        var components = URLComponents(url: AppConfig.apiBaseURL.appendingPathComponent("posts"), resolvingAgainstBaseURL: false)
        guard components != nil else { throw WordPressServiceError.invalidURL }
        components?.queryItems = [
            URLQueryItem(name: "per_page", value: String(limit)),
            URLQueryItem(name: "_embed", value: "1"),
            URLQueryItem(name: "orderby", value: "date"),
            URLQueryItem(name: "order", value: "desc")
        ]
        if let search, !search.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            components?.queryItems?.append(URLQueryItem(name: "search", value: search))
        }
        guard let url = components?.url else { throw WordPressServiceError.invalidURL }

        var request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: AppConfig.requestTimeout)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("DermatoMarocApp/2.0", forHTTPHeaderField: "User-Agent")

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw WordPressServiceError.invalidResponse
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            throw WordPressServiceError.serverStatus(httpResponse.statusCode)
        }
        return try JSONDecoder().decode([WordPressPost].self, from: data)
    }
}

@MainActor
final class ArticleStore: ObservableObject {
    @Published private(set) var latestPosts: [WordPressPost] = []
    @Published private(set) var isLoadingLatest = false
    @Published private(set) var latestError: String?
    private var hasLoadedLatest = false

    func loadLatestIfNeeded() async {
        guard !hasLoadedLatest, !isLoadingLatest else { return }
        await loadLatest()
    }

    func loadLatest() async {
        guard !isLoadingLatest else { return }
        isLoadingLatest = true
        latestError = nil
        defer { isLoadingLatest = false }
        do {
            latestPosts = try await WordPressService.fetchPosts(limit: 8)
            hasLoadedLatest = true
        } catch {
            latestError = error.localizedDescription
        }
    }
}

@MainActor
final class BookmarkStore: ObservableObject {
    @Published private(set) var articles: [SavedArticle] = []
    private let storageKey = "com.dermatomaroc.savedArticles.v1"

    init() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([SavedArticle].self, from: data) else { return }
        articles = decoded
    }

    func contains(_ id: String) -> Bool {
        articles.contains { $0.id == id }
    }

    func toggle(_ article: SavedArticle) {
        if contains(article.id) {
            articles.removeAll { $0.id == article.id }
        } else {
            articles.insert(article, at: 0)
        }
        persist()
    }

    func remove(_ article: SavedArticle) {
        articles.removeAll { $0.id == article.id }
        persist()
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(articles) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}
