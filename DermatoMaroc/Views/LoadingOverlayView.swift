import SwiftUI

struct LoadingOverlayView: View {
    let progress: Double

    var body: some View {
        ZStack {
            Color(uiColor: .systemBackground)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                ZStack {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [AppConfig.brandPrimary, AppConfig.brandSecondary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 84, height: 84)
                        .shadow(color: AppConfig.brandPrimary.opacity(0.25), radius: 14, y: 8)

                    Image(systemName: "cross.case.fill")
                        .font(.system(size: 36, weight: .semibold))
                        .foregroundColor(.white)
                }

                VStack(spacing: 6) {
                    Text(AppConfig.appName)
                        .font(.title2.weight(.bold))
                        .foregroundColor(.primary)

                    Text(AppConfig.tagline)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                VStack(spacing: 10) {
                    ProgressView(value: min(max(progress, 0.1), 1.0), total: 1.0)
                        .progressViewStyle(.linear)
                        .tint(AppConfig.brandPrimary)
                        .frame(width: 180)

                    Text("Loading...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 8)
            }
            .padding(32)
        }
    }
}
