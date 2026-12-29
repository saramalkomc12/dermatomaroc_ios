import SwiftUI

struct OfflineErrorView: View {
    let error: WebErrorState
    let onRetry: () -> Void

    var body: some View {
        ZStack {
            Color(uiColor: .systemBackground)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(AppConfig.brandPrimary.opacity(0.12))
                        .frame(width: 88, height: 88)

                    Image(systemName: error.isOffline ? "wifi.slash" : "exclamationmark.triangle.fill")
                        .font(.system(size: 36, weight: .medium))
                        .foregroundColor(AppConfig.brandPrimary)
                }

                VStack(spacing: 8) {
                    Text(error.title)
                        .font(.title3.weight(.bold))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)

                    Text(error.message)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 290)
                }

                Button(action: onRetry) {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.clockwise")
                            .font(.subheadline.weight(.semibold))
                        Text("Try Again")
                            .font(.subheadline.weight(.semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 12)
                    .background(AppConfig.brandPrimary)
                    .clipShape(Capsule())
                }
                .padding(.top, 6)
            }
            .padding(32)
        }
    }
}
