import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var networkMonitor: NetworkMonitor
    @StateObject private var viewModel = WebViewModel()

    private var shouldShowOfflineBanner: Bool {
        !networkMonitor.isConnected && viewModel.hasCompletedInitialLoad && viewModel.errorState == nil
    }

    private var shouldShowErrorScreen: Bool {
        if viewModel.errorState != nil {
            return true
        }
        return !networkMonitor.isConnected && !viewModel.hasCompletedInitialLoad
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color(uiColor: .systemBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                if shouldShowOfflineBanner {
                    HStack(spacing: 8) {
                        Image(systemName: "wifi.slash")
                            .font(.footnote.weight(.semibold))
                        Text("You're offline")
                            .font(.footnote.weight(.semibold))
                        Spacer()
                        Button("Retry") {
                            viewModel.retry()
                        }
                        .font(.footnote.weight(.bold))
                        .foregroundColor(.white)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.red.opacity(0.9))
                    .transition(.move(edge: .top).combined(with: .opacity))
                }

                ZStack(alignment: .top) {
                    WebViewContainer(viewModel: viewModel)
                        .ignoresSafeArea(.container, edges: .bottom)

                    // Slim native top progress bar during page navigations
                    if viewModel.isLoading && viewModel.hasCompletedInitialLoad && viewModel.estimatedProgress < 1.0 {
                        ProgressView(value: max(viewModel.estimatedProgress, 0.08), total: 1.0)
                            .progressViewStyle(.linear)
                            .tint(AppConfig.brandPrimary)
                            .scaleEffect(x: 1, y: 0.75, anchor: .top)
                            .transition(.opacity)
                    }
                }
            }

            // Native full-screen initial loader before first paint
            if !viewModel.hasCompletedInitialLoad && !shouldShowErrorScreen {
                LoadingOverlayView(progress: viewModel.estimatedProgress)
                    .transition(.opacity)
            }

            // Native offline / connection error screen
            if shouldShowErrorScreen {
                let error = viewModel.errorState ?? WebErrorState(
                    title: "No Internet Connection",
                    message: "Connect to Wi-Fi or cellular data to browse DermatoMaroc.",
                    isOffline: true
                )
                OfflineErrorView(error: error) {
                    viewModel.retry()
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.hasCompletedInitialLoad)
        .animation(.easeInOut(duration: 0.2), value: shouldShowOfflineBanner)
        .animation(.easeInOut(duration: 0.2), value: shouldShowErrorScreen)
        .onChange(of: networkMonitor.isConnected) { isConnected in
            if isConnected && (viewModel.errorState != nil || !viewModel.hasCompletedInitialLoad) {
                viewModel.retry()
            }
        }
    }
}
