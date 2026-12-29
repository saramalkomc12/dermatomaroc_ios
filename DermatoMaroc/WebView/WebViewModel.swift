import Combine
import Foundation
import WebKit

struct WebErrorState: Equatable {
    let title: String
    let message: String
    let isOffline: Bool
}

@MainActor
final class WebViewModel: ObservableObject {
    @Published var isLoading: Bool = true
    @Published var hasCompletedInitialLoad: Bool = false
    @Published var estimatedProgress: Double = 0.0
    @Published var canGoBack: Bool = false
    @Published var canGoForward: Bool = false
    @Published var errorState: WebErrorState?

    weak var webView: WKWebView?
    private let initialURL: URL

    init(initialURL: URL = AppConfig.homeURL) {
        self.initialURL = initialURL
    }

    func loadInitialPage() {
        load(initialURL)
    }

    func loadHome() {
        load(AppConfig.homeURL)
    }

    func load(_ url: URL) {
        errorState = nil
        isLoading = true
        let request = URLRequest(
            url: url,
            cachePolicy: .returnCacheDataElseLoad,
            timeoutInterval: AppConfig.requestTimeout
        )
        webView?.load(request)
    }

    func reload() {
        errorState = nil
        if let webView, webView.url != nil {
            isLoading = true
            webView.reload()
        } else {
            load(initialURL)
        }
    }

    func retry() {
        reload()
    }

    func goBack() {
        guard let webView, webView.canGoBack else { return }
        webView.goBack()
    }

    func goForward() {
        guard let webView, webView.canGoForward else { return }
        webView.goForward()
    }

    func handleNavigationFailure(_ error: Error) {
        let nsError = error as NSError

        // Ignore benign cancellations caused by redirects or rapid tapping.
        if nsError.domain == NSURLErrorDomain && nsError.code == NSURLErrorCancelled {
            return
        }
        // Ignore WebKit frame load interruptions (e.g., external link handoff).
        if nsError.domain == "WebKitErrorDomain" && nsError.code == 102 {
            return
        }

        let offlineCodes: Set<Int> = [
            NSURLErrorNotConnectedToInternet,
            NSURLErrorNetworkConnectionLost,
            NSURLErrorDataNotAllowed,
            NSURLErrorInternationalRoamingOff
        ]

        let isOffline = nsError.domain == NSURLErrorDomain && offlineCodes.contains(nsError.code)

        if isOffline {
            errorState = WebErrorState(
                title: "No Internet Connection",
                message: "Please check your Wi-Fi or cellular data and try again.",
                isOffline: true
            )
        } else if nsError.domain == NSURLErrorDomain && nsError.code == NSURLErrorTimedOut {
            errorState = WebErrorState(
                title: "Connection Timed Out",
                message: "DermatoMaroc is taking too long to respond. Please try again.",
                isOffline: false
            )
        } else {
            errorState = WebErrorState(
                title: "Unable to Load Page",
                message: nsError.localizedDescription,
                isOffline: false
            )
        }

        isLoading = false
    }

    func handleHTTPStatusError(statusCode: Int) {
        errorState = WebErrorState(
            title: "Server Unavailable (\(statusCode))",
            message: "DermatoMaroc returned an unexpected error. Please try again in a moment.",
            isOffline: false
        )
        isLoading = false
    }
}
