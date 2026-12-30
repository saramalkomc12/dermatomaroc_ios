import SwiftUI

struct WebBrowserView: View {
    let page: AppPage
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: WebViewModel

    init(page: AppPage) {
        self.page = page
        _viewModel = StateObject(wrappedValue: WebViewModel(initialURL: page.url))
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(AppConfig.brandDeep)
                        .frame(width: 34, height: 34)
                        .background(Color(uiColor: .secondarySystemBackground), in: Circle())
                }
                .accessibilityLabel("Close page")

                VStack(alignment: .leading, spacing: 2) {
                    Text(page.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    Text("dermatomaroc.com")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button { viewModel.goBack() } label: {
                    Image(systemName: "chevron.left")
                        .foregroundStyle(viewModel.canGoBack ? AppConfig.brandPrimary : Color.gray.opacity(0.65))
                }
                .disabled(!viewModel.canGoBack)
                .accessibilityLabel("Go back")
                Button { viewModel.reload() } label: {
                    Image(systemName: "arrow.clockwise").foregroundStyle(AppConfig.brandPrimary)
                }
                .accessibilityLabel("Reload page")
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color(uiColor: .systemBackground))

            if viewModel.isLoading && viewModel.hasCompletedInitialLoad {
                ProgressView(value: max(viewModel.estimatedProgress, 0.08))
                    .progressViewStyle(.linear)
                    .tint(AppConfig.brandPrimary)
            }

            ZStack {
                WebViewContainer(viewModel: viewModel)
                if !viewModel.hasCompletedInitialLoad && viewModel.errorState == nil {
                    LoadingOverlayView(progress: viewModel.estimatedProgress)
                }
                if let error = viewModel.errorState {
                    OfflineErrorView(error: error) { viewModel.retry() }
                }
            }
        }
        .background(Color(uiColor: .systemBackground))
    }
}
