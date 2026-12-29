import SwiftUI

struct AppPage: Identifiable {
    let title: String
    let url: URL
    var id: String { url.absoluteString }
}

private enum AppTab: Hashable {
    case home
    case search
    case images
    case saved
    case more
}

struct ContentView: View {
    @EnvironmentObject private var networkMonitor: NetworkMonitor
    @StateObject private var articleStore = ArticleStore()
    @StateObject private var bookmarkStore = BookmarkStore()
    @State private var selectedTab: AppTab = .home
    @State private var presentedPage: AppPage?

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeScreen(
                    store: articleStore,
                    onOpenPage: openPage,
                    onSelectSearch: { selectedTab = .search }
                )
            }
            .tabItem { Label("Home", systemImage: "house.fill") }
            .tag(AppTab.home)

            NavigationStack {
                SearchScreen(onOpenPage: openPage)
            }
            .tabItem { Label("Search", systemImage: "magnifyingglass") }
            .tag(AppTab.search)

            NavigationStack {
                ImageBankScreen(onOpenPage: openPage)
            }
            .tabItem { Label("Images", systemImage: "photo.on.rectangle.angled") }
            .tag(AppTab.images)

            NavigationStack {
                SavedScreen(onOpenPage: openPage)
            }
            .tabItem { Label("Saved", systemImage: "bookmark") }
            .tag(AppTab.saved)
            .badge(bookmarkStore.articles.count == 0 ? 0 : bookmarkStore.articles.count)

            NavigationStack {
                MoreScreen(onOpenPage: openPage)
            }
            .tabItem { Label("More", systemImage: "square.grid.2x2") }
            .tag(AppTab.more)
        }
        .tint(AppConfig.brandPrimary)
        .environmentObject(bookmarkStore)
        .sheet(item: $presentedPage) { page in
            WebBrowserView(page: page)
                .presentationDragIndicator(.visible)
        }
        .overlay(alignment: .top) {
            if !networkMonitor.isConnected {
                HStack(spacing: 8) {
                    Image(systemName: "wifi.slash")
                    Text("Offline mode — saved items remain available")
                        .font(.caption.weight(.semibold))
                    Spacer(minLength: 0)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(AppConfig.brandDeep)
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(2)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: networkMonitor.isConnected)
    }

    private func openPage(_ page: AppPage) {
        presentedPage = page
    }
}
