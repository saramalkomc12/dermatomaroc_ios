import SwiftUI
import UIKit
import WebKit

struct WebViewContainer: UIViewRepresentable {
    @ObservedObject var viewModel: WebViewModel

    func makeCoordinator() -> Coordinator {
        Coordinator(viewModel: viewModel)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.websiteDataStore = .default()
        configuration.applicationNameForUserAgent = AppConfig.userAgentSuffix

        let preferences = WKWebpagePreferences()
        preferences.allowsContentJavaScript = true
        configuration.defaultWebpagePreferences = preferences

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.allowsLinkPreview = true
        webView.scrollView.bounces = true
        webView.scrollView.alwaysBounceVertical = true
        webView.isOpaque = false
        webView.backgroundColor = .systemBackground
        webView.scrollView.backgroundColor = .systemBackground

        // Native pull-to-refresh
        let refreshControl = UIRefreshControl()
        refreshControl.tintColor = UIColor(AppConfig.brandPrimary)
        refreshControl.addTarget(
            context.coordinator,
            action: #selector(Coordinator.handlePullToRefresh(_:)),
            for: .valueChanged
        )
        webView.scrollView.refreshControl = refreshControl

        context.coordinator.bind(webView: webView, refreshControl: refreshControl)
        viewModel.webView = webView
        viewModel.loadInitialPage()

        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        // Navigation and reloads are driven explicitly via WebViewModel to prevent reload loops.
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        private let viewModel: WebViewModel
        private weak var webView: WKWebView?
        private weak var refreshControl: UIRefreshControl?
        private var observations: [NSKeyValueObservation] = []

        init(viewModel: WebViewModel) {
            self.viewModel = viewModel
        }

        deinit {
            observations.forEach { $0.invalidate() }
            observations.removeAll()
        }

        func bind(webView: WKWebView, refreshControl: UIRefreshControl) {
            self.webView = webView
            self.refreshControl = refreshControl

            observations = [
                webView.observe(\.estimatedProgress, options: [.new]) { [weak self] webView, _ in
                    let progress = webView.estimatedProgress
                    Task { @MainActor [weak self] in
                        self?.viewModel.estimatedProgress = progress
                    }
                },
                webView.observe(\.isLoading, options: [.new]) { [weak self] webView, _ in
                    let loading = webView.isLoading
                    Task { @MainActor [weak self] in
                        self?.viewModel.isLoading = loading
                    }
                },
                webView.observe(\.canGoBack, options: [.new]) { [weak self] webView, _ in
                    let canGoBack = webView.canGoBack
                    Task { @MainActor [weak self] in
                        self?.viewModel.canGoBack = canGoBack
                    }
                },
                webView.observe(\.canGoForward, options: [.new]) { [weak self] webView, _ in
                    let canGoForward = webView.canGoForward
                    Task { @MainActor [weak self] in
                        self?.viewModel.canGoForward = canGoForward
                    }
                }
            ]
        }

        @objc func handlePullToRefresh(_ sender: UIRefreshControl) {
            Task { @MainActor [weak self] in
                self?.viewModel.reload()
            }
        }

        private func endRefreshingIfNeeded() {
            if let refreshControl, refreshControl.isRefreshing {
                refreshControl.endRefreshing()
            }
        }

        // MARK: - WKNavigationDelegate

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            Task { @MainActor [weak self] in
                self?.viewModel.errorState = nil
                self?.viewModel.isLoading = true
            }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            endRefreshingIfNeeded()
            Task { @MainActor [weak self] in
                self?.viewModel.errorState = nil
                self?.viewModel.isLoading = false
                self?.viewModel.hasCompletedInitialLoad = true
            }
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            endRefreshingIfNeeded()
            Task { @MainActor [weak self] in
                self?.viewModel.handleNavigationFailure(error)
            }
        }

        func webView(
            _ webView: WKWebView,
            didFailProvisionalNavigation navigation: WKNavigation!,
            withError error: Error
        ) {
            endRefreshingIfNeeded()
            Task { @MainActor [weak self] in
                self?.viewModel.handleNavigationFailure(error)
            }
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            // Recover automatically if iOS purges the WebKit process under memory pressure.
            webView.reload()
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }

            let scheme = url.scheme?.lowercased() ?? ""

            // Allow internal web schemes (e.g., about:blank, data:, blob:).
            if ["about", "data", "blob"].contains(scheme) {
                decisionHandler(.allow)
                return
            }

            // Hand off phone, email, SMS, WhatsApp, and custom app schemes to iOS.
            if !["http", "https"].contains(scheme) {
                if UIApplication.shared.canOpenURL(url) {
                    UIApplication.shared.open(url)
                }
                decisionHandler(.cancel)
                return
            }

            // Keep subframes (embedded videos, widgets) inside the page.
            if let targetFrame = navigationAction.targetFrame, !targetFrame.isMainFrame {
                decisionHandler(.allow)
                return
            }

            // Open user-tapped external links in Safari so the user stays anchored in DermatoMaroc.
            if navigationAction.navigationType == .linkActivated && !AppConfig.isInternalHost(url) {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
                return
            }

            decisionHandler(.allow)
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationResponse: WKNavigationResponse,
            decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void
        ) {
            if navigationResponse.isForMainFrame,
               let httpResponse = navigationResponse.response as? HTTPURLResponse,
               httpResponse.statusCode >= 500 {
                endRefreshingIfNeeded()
                let statusCode = httpResponse.statusCode
                Task { @MainActor [weak self] in
                    self?.viewModel.handleHTTPStatusError(statusCode: statusCode)
                }
                decisionHandler(.cancel)
                return
            }
            decisionHandler(.allow)
        }

        // MARK: - WKUIDelegate

        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            // Handle target="_blank" links cleanly.
            if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
                if AppConfig.isInternalHost(url) {
                    webView.load(navigationAction.request)
                } else {
                    UIApplication.shared.open(url)
                }
            }
            return nil
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptAlertPanelWithMessage message: String,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping () -> Void
        ) {
            guard let presenter = topViewController(for: webView) else {
                completionHandler()
                return
            }

            let alert = UIAlertController(title: AppConfig.appName, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                completionHandler()
            })
            presenter.present(alert, animated: true)
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptConfirmPanelWithMessage message: String,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping (Bool) -> Void
        ) {
            guard let presenter = topViewController(for: webView) else {
                completionHandler(false)
                return
            }

            let alert = UIAlertController(title: AppConfig.appName, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
                completionHandler(false)
            })
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                completionHandler(true)
            })
            presenter.present(alert, animated: true)
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptTextInputPanelWithPrompt prompt: String,
            defaultText: String?,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping (String?) -> Void
        ) {
            guard let presenter = topViewController(for: webView) else {
                completionHandler(nil)
                return
            }

            let alert = UIAlertController(title: AppConfig.appName, message: prompt, preferredStyle: .alert)
            alert.addTextField { textField in
                textField.text = defaultText
            }
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
                completionHandler(nil)
            })
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                completionHandler(alert.textFields?.first?.text)
            })
            presenter.present(alert, animated: true)
        }

        private func topViewController(for webView: WKWebView) -> UIViewController? {
            var root = webView.window?.rootViewController
            if root == nil {
                root = UIApplication.shared.connectedScenes
                    .compactMap { $0 as? UIWindowScene }
                    .flatMap { $0.windows }
                    .first { $0.isKeyWindow }?
                    .rootViewController
            }
            while let presented = root?.presentedViewController {
                root = presented
            }
            return root
        }
    }
}
