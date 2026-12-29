import SwiftUI

private struct MoreLink: Identifiable {
    let title: String
    let subtitle: String
    let symbol: String
    let url: URL
    var id: String { title }
}

private struct QuickLink: Identifiable {
    let title: String
    let subtitle: String
    let symbol: String
    let url: URL
    var id: String { title }
}

struct HomeScreen: View {
    @ObservedObject var store: ArticleStore
    let onOpenPage: (AppPage) -> Void
    let onSelectSearch: () -> Void

    private let quickLinks = [
        QuickLink(title: "Clinical cases", subtitle: "Case-based learning", symbol: "cross.case", url: AppConfig.clinicalCasesURL),
        QuickLink(title: "Image bank", subtitle: "Browse the visual atlas", symbol: "photo.stack", url: AppConfig.imageBankURL),
        QuickLink(title: "Topographic", subtitle: "Explore by body region", symbol: "figure.stand", url: AppConfig.topographicURL)
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 23) {
                header
                heroCard
                searchShortcut
                quickAccessSection
                latestSection
                footer
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .toolbar(.hidden, for: .navigationBar)
        .task { await store.loadLatestIfNeeded() }
    }

    private var header: some View {
        HStack(spacing: 11) {
            ZStack {
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(LinearGradient(colors: [AppConfig.brandPrimary, AppConfig.brandSecondary], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 48, height: 48)
                Image(systemName: "cross.case.fill")
                    .font(.system(size: 23, weight: .semibold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("DermatoMaroc")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(AppConfig.brandDeep)
                Text("Clinical dermatology reference")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button(action: onSelectSearch) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(AppConfig.brandPrimary)
                    .frame(width: 44, height: 44)
                    .background(.white, in: Circle())
                    .overlay(Circle().stroke(Color.black.opacity(0.045), lineWidth: 1))
            }
            .accessibilityLabel("Search articles")
        }
        .padding(.vertical, 4)
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Label("MEDICAL KNOWLEDGE", systemImage: "sparkles")
                    .font(.caption2.weight(.bold))
                    .tracking(1.1)
                    .foregroundStyle(.white.opacity(0.78))
                Spacer()
                Image(systemName: "stethoscope")
                    .font(.system(size: 23, weight: .light))
                    .foregroundStyle(.white.opacity(0.75))
            }
            Text("Dermatology,\nwithin reach.")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
            Text("Clinical cases, visual resources and practical learning from DermatoMaroc.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.82))
                .fixedSize(horizontal: false, vertical: true)
            Button {
                onOpenPage(AppPage(title: "Dermatologie", url: AppConfig.dermatologyURL))
            } label: {
                HStack(spacing: 8) {
                    Text("Explore dermatology")
                    Image(systemName: "arrow.up.right")
                }
                .font(.subheadline.weight(.bold))
                .foregroundStyle(AppConfig.brandDeep)
                .padding(.horizontal, 15)
                .padding(.vertical, 11)
                .background(.white, in: Capsule())
            }
            .padding(.top, 2)
        }
        .padding(21)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            ZStack(alignment: .bottomTrailing) {
                LinearGradient(colors: [AppConfig.brandDeep, AppConfig.brandPrimary, AppConfig.brandSecondary], startPoint: .topLeading, endPoint: .bottomTrailing)
                Circle()
                    .stroke(.white.opacity(0.09), lineWidth: 28)
                    .frame(width: 170, height: 170)
                    .offset(x: 54, y: 72)
                Circle()
                    .fill(.white.opacity(0.045))
                    .frame(width: 120, height: 120)
                    .offset(x: 35, y: 45)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
        .shadow(color: AppConfig.brandDeep.opacity(0.16), radius: 18, y: 9)
    }

    private var searchShortcut: some View {
        Button(action: onSelectSearch) {
            HStack(spacing: 11) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(AppConfig.brandPrimary)
                Text("Search a condition, case or topic")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 15)
            .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.black.opacity(0.05), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var quickAccessSection: some View {
        VStack(alignment: .leading, spacing: 13) {
            SectionHeading(title: "Explore the library", subtitle: "Your essential sections")
            VStack(spacing: 10) {
                ForEach(quickLinks) { link in
                    Button {
                        onOpenPage(AppPage(title: link.title, url: link.url))
                    } label: {
                        HStack(spacing: 13) {
                            Image(systemName: link.symbol)
                                .font(.system(size: 19, weight: .semibold))
                                .foregroundStyle(AppConfig.brandPrimary)
                                .frame(width: 46, height: 46)
                                .background(AppConfig.brandPrimary.opacity(0.09), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(link.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.primary)
                                Text(link.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(12)
                        .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var latestSection: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack(alignment: .lastTextBaseline) {
                SectionHeading(title: "Latest articles", subtitle: "Recently published on DermatoMaroc")
                Spacer()
                Button("View all") {
                    onOpenPage(AppPage(title: "DermatoMaroc", url: AppConfig.homeURL))
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppConfig.brandPrimary)
            }

            if store.isLoadingLatest && store.latestPosts.isEmpty {
                HStack { Spacer(); ProgressView().tint(AppConfig.brandPrimary); Spacer() }
                    .padding(.vertical, 26)
            } else if let error = store.latestError, store.latestPosts.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "wifi.exclamationmark")
                        .font(.system(size: 28))
                        .foregroundStyle(AppConfig.brandPrimary)
                    Text("Articles unavailable").font(.headline)
                    Text(error).font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    Button("Try again") { Task { await store.loadLatest() } }
                        .buttonStyle(.borderedProminent)
                        .tint(AppConfig.brandPrimary)
                }
                .frame(maxWidth: .infinity)
                .padding(20)
                .background(.white, in: RoundedRectangle(cornerRadius: 17))
            } else if store.latestPosts.isEmpty {
                Text("No articles are available right now.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white, in: RoundedRectangle(cornerRadius: 16))
            } else {
                VStack(spacing: 10) {
                    ForEach(store.latestPosts) { post in
                        ArticleRow(post: post) {
                            onOpenPage(AppPage(title: post.plainTitle, url: URL(string: post.link) ?? AppConfig.homeURL))
                        }
                    }
                }
            }
        }
    }

    private var footer: some View {
        HStack {
            Image(systemName: "heart.text.square.fill")
                .foregroundStyle(AppConfig.brandSecondary)
            Text("An educational resource for healthcare professionals")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
    }
}

struct SearchScreen: View {
    let onOpenPage: (AppPage) -> Void
    @State private var query = ""
    @State private var results: [WordPressPost] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var hasSearched = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Search")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(AppConfig.brandDeep)
                    Text("Find clinical cases and dermatology topics.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundStyle(AppConfig.brandPrimary)
                    TextField("e.g. psoriasis, hair, acne…", text: $query)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.search)
                        .onSubmit { Task { await performSearch() } }
                    if !query.isEmpty {
                        Button { query = ""; results = []; hasSearched = false; errorMessage = nil } label: {
                            Image(systemName: "xmark.circle.fill").foregroundStyle(.tertiary)
                        }
                        .accessibilityLabel("Clear search")
                    }
                    Button { Task { await performSearch() } } label: {
                        Image(systemName: "arrow.right")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(width: 38, height: 38)
                            .background(AppConfig.brandPrimary, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .accessibilityLabel("Submit search")
                }
                .padding(9)
                .background(.white, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 17).stroke(Color.black.opacity(0.06), lineWidth: 1))

                if isLoading {
                    HStack { Spacer(); ProgressView("Searching DermatoMaroc…").tint(AppConfig.brandPrimary); Spacer() }
                        .padding(.vertical, 24)
                } else if let errorMessage {
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Search could not be completed", systemImage: "exclamationmark.triangle")
                            .font(.headline)
                        Text(errorMessage).font(.caption).foregroundStyle(.secondary)
                        Button("Search on the website") {
                            onOpenPage(AppPage(title: "Website search", url: AppConfig.searchURL(for: query)))
                        }
                        .buttonStyle(.borderedProminent).tint(AppConfig.brandPrimary)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white, in: RoundedRectangle(cornerRadius: 18))
                } else if hasSearched && results.isEmpty {
                    VStack(spacing: 9) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 28))
                            .foregroundStyle(.secondary)
                        Text("No results found").font(.headline)
                        Text("Try another medical term or search the full website.")
                            .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 32)
                } else if hasSearched {
                    Text("\(results.count) results")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    VStack(spacing: 10) {
                        ForEach(results) { post in
                            ArticleRow(post: post) {
                                onOpenPage(AppPage(title: post.plainTitle, url: URL(string: post.link) ?? AppConfig.homeURL))
                            }
                        }
                    }
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeading(title: "Browse popular sections", subtitle: "Start exploring the reference library")
                        SearchSuggestion(title: "Clinical cases", symbol: "cross.case", action: {
                            onOpenPage(AppPage(title: "Clinical cases", url: AppConfig.clinicalCasesURL))
                        })
                        SearchSuggestion(title: "Dermatology", symbol: "cross.circle", action: {
                            onOpenPage(AppPage(title: "Dermatology", url: AppConfig.dermatologyURL))
                        })
                        SearchSuggestion(title: "Topographic dermatology", symbol: "figure.stand", action: {
                            onOpenPage(AppPage(title: "Topographic dermatology", url: AppConfig.topographicURL))
                        })
                    }
                }
            }
            .padding(18)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .toolbar(.hidden, for: .navigationBar)
    }

    @MainActor
    private func performSearch() async {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else { return }
        isLoading = true
        hasSearched = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            results = try await WordPressService.fetchPosts(search: term, limit: 30)
        } catch {
            results = []
            errorMessage = error.localizedDescription
        }
    }
}

struct ImageBankScreen: View {
    let onOpenPage: (AppPage) -> Void
    private let letters = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ").map { String($0) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Image bank")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(AppConfig.brandDeep)
                    Text("Explore the DermatoMaroc visual index and its clinical image resources.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Button {
                    onOpenPage(AppPage(title: "DermatoMaroc image bank", url: AppConfig.imageBankURL))
                } label: {
                    HStack(spacing: 15) {
                        Image(systemName: "photo.stack.fill")
                            .font(.system(size: 27))
                            .foregroundStyle(.white)
                            .frame(width: 58, height: 58)
                            .background(.white.opacity(0.15), in: RoundedRectangle(cornerRadius: 17))
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Open image index")
                                .font(.headline.weight(.bold))
                                .foregroundStyle(.white)
                            Text("Browse the original A–Z image bank")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.8))
                        }
                        Spacer()
                        Image(systemName: "arrow.up.right").foregroundStyle(.white)
                    }
                    .padding(18)
                    .background(LinearGradient(colors: [AppConfig.brandDeep, AppConfig.brandPrimary], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 22))
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeading(title: "Anatomical approach", subtitle: "Explore cases by body region")
                    Button {
                        onOpenPage(AppPage(title: "Topographic dermatology", url: AppConfig.topographicURL))
                    } label: {
                        HStack {
                            Image(systemName: "figure.stand")
                                .font(.system(size: 22))
                                .foregroundStyle(AppConfig.brandPrimary)
                                .frame(width: 48, height: 48)
                                .background(AppConfig.brandPrimary.opacity(0.09), in: RoundedRectangle(cornerRadius: 14))
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Topographic dermatology").font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
                                Text("Scalp, face, limbs, trunk and other regions").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
                        }
                        .padding(13)
                        .background(.white, in: RoundedRectangle(cornerRadius: 17))
                    }
                    .buttonStyle(.plain)
                }

                VStack(alignment: .leading, spacing: 10) {
                    SectionHeading(title: "Alphabetical index", subtitle: "Open the website index to choose a letter")
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 6), spacing: 8) {
                        ForEach(letters, id: \.self) { letter in
                            Button {
                                onOpenPage(AppPage(title: "Image bank — \(letter)", url: AppConfig.imageBankURL))
                            } label: {
                                Text(letter)
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(AppConfig.brandPrimary)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 43)
                                    .background(.white, in: RoundedRectangle(cornerRadius: 12))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Open image bank index at letter \(letter)")
                        }
                    }
                    Text("The alphabetical buttons open the source index; select the letter there to see its original entries.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(18)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct SavedScreen: View {
    @EnvironmentObject private var bookmarks: BookmarkStore
    let onOpenPage: (AppPage) -> Void

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 17) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Saved articles")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(AppConfig.brandDeep)
                    Text("Keep useful clinical references close at hand.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                if bookmarks.articles.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "bookmark")
                            .font(.system(size: 31))
                            .foregroundStyle(AppConfig.brandPrimary)
                        Text("No saved articles").font(.headline)
                        Text("Tap the bookmark icon on any article to save it here.")
                            .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 48)
                } else {
                    VStack(spacing: 10) {
                        ForEach(bookmarks.articles) { article in
                            SavedArticleRow(article: article) {
                                onOpenPage(AppPage(title: article.title, url: URL(string: article.url) ?? AppConfig.homeURL))
                            }
                        }
                    }
                }
            }
            .padding(18)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct MoreScreen: View {
    let onOpenPage: (AppPage) -> Void

    private let links: [MoreLink] = [
        MoreLink(title: "Dermatology", subtitle: "Main dermatology section", symbol: "cross.circle", url: AppConfig.dermatologyURL),
        MoreLink(title: "Clinical cases", subtitle: "Case reports and diagnostic discussions", symbol: "cross.case", url: AppConfig.clinicalCasesURL),
        MoreLink(title: "Topographic dermatology", subtitle: "Browse by anatomical region", symbol: "figure.stand", url: AppConfig.topographicURL),
        MoreLink(title: "About DermatoMaroc", subtitle: "The project and its mission", symbol: "info.circle", url: AppConfig.aboutURL),
        MoreLink(title: "Open full website", subtitle: "Visit the complete DermatoMaroc website", symbol: "safari", url: AppConfig.homeURL)
    ]

    var body: some View {
        List {
            Section {
                ForEach(links) { item in
                    Button {
                        onOpenPage(AppPage(title: item.title, url: item.url))
                    } label: {
                        HStack(spacing: 13) {
                            Image(systemName: item.symbol)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(AppConfig.brandPrimary)
                                .frame(width: 38, height: 38)
                                .background(AppConfig.brandPrimary.opacity(0.09), in: RoundedRectangle(cornerRadius: 11))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.title).font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
                                Text(item.subtitle).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            } header: {
                Text("DermatoMaroc")
            }

            Section {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("2.0.0")
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Text("Content")
                    Spacer()
                    Text("dermatomaroc.com")
                        .foregroundStyle(.secondary)
                }
            } footer: {
                Text("DermatoMaroc is an educational dermatology reference. Clinical decisions should rely on professional judgement and appropriate medical sources.")
                    .padding(.top, 8)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color(uiColor: .systemGroupedBackground))
        .toolbar(.hidden, for: .navigationBar)
    }
}

private struct ArticleRow: View {
    @EnvironmentObject private var bookmarks: BookmarkStore
    let post: WordPressPost
    let onOpen: () -> Void

    private var saved: Bool { bookmarks.contains(String(post.id)) }

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onOpen) {
                HStack(spacing: 12) {
                    articleImage
                    VStack(alignment: .leading, spacing: 6) {
                        Text(post.plainTitle.isEmpty ? "Untitled article" : post.plainTitle)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                        if !post.plainExcerpt.isEmpty {
                            Text(post.plainExcerpt)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                        }
                        Text(formattedDate(post.date))
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(AppConfig.brandPrimary)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button {
                bookmarks.toggle(post.savedRepresentation)
            } label: {
                Image(systemName: saved ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(saved ? AppConfig.brandPrimary : .secondary)
                    .frame(width: 34, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(saved ? "Remove bookmark" : "Save article")
        }
        .padding(11)
        .background(.white, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 17).stroke(Color.black.opacity(0.045), lineWidth: 1))
    }

    @ViewBuilder
    private var articleImage: some View {
        if let imageURL = post.imageURL {
            AsyncImage(url: imageURL) { phase in
                if let image = phase.image {
                    image.resizable().scaledToFill()
                } else {
                    imagePlaceholder
                }
            }
            .frame(width: 92, height: 94)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        } else {
            imagePlaceholder.frame(width: 92, height: 94)
        }
    }

    private var imagePlaceholder: some View {
        ZStack {
            AppConfig.brandPrimary.opacity(0.08)
            Image(systemName: "cross.case.fill")
                .font(.system(size: 24))
                .foregroundStyle(AppConfig.brandPrimary.opacity(0.7))
        }
        .frame(width: 92, height: 94)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

private struct SavedArticleRow: View {
    @EnvironmentObject private var bookmarks: BookmarkStore
    let article: SavedArticle
    let onOpen: () -> Void

    var body: some View {
        HStack(spacing: 11) {
            Button(action: onOpen) {
                HStack(spacing: 12) {
                    if let rawImage = article.imageURL, let url = URL(string: rawImage) {
                        AsyncImage(url: url) { phase in
                            if let image = phase.image { image.resizable().scaledToFill() }
                            else { savedPlaceholder }
                        }
                        .frame(width: 82, height: 82)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    } else {
                        savedPlaceholder.frame(width: 82, height: 82).clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    VStack(alignment: .leading, spacing: 5) {
                        Text(article.title).font(.subheadline.weight(.semibold)).foregroundStyle(.primary).lineLimit(2)
                        Text(article.excerpt).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                    }
                    Spacer(minLength: 0)
                }
            }
            .buttonStyle(.plain)
            Button {
                bookmarks.remove(article)
            } label: {
                Image(systemName: "trash")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .frame(width: 34, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove saved article")
        }
        .padding(11)
        .background(.white, in: RoundedRectangle(cornerRadius: 17))
    }

    private var savedPlaceholder: some View {
        ZStack {
            AppConfig.brandPrimary.opacity(0.08)
            Image(systemName: "photo").font(.title3).foregroundStyle(AppConfig.brandPrimary)
        }
    }
}

private struct SearchSuggestion: View {
    let title: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 11) {
                Image(systemName: symbol).foregroundStyle(AppConfig.brandPrimary).frame(width: 24)
                Text(title).font(.subheadline.weight(.medium)).foregroundStyle(.primary)
                Spacer()
                Image(systemName: "arrow.up.right").font(.caption).foregroundStyle(.tertiary)
            }
            .padding(13)
            .background(.white, in: RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }
}

private struct SectionHeading: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.headline.weight(.bold)).foregroundStyle(AppConfig.brandDeep)
            Text(subtitle).font(.caption).foregroundStyle(.secondary)
        }
    }
}

private func formattedDate(_ rawDate: String?) -> String {
    guard let rawDate else { return "DermatoMaroc" }
    let isoFormatter = ISO8601DateFormatter()
    var parsedDate = isoFormatter.date(from: rawDate)
    if parsedDate == nil {
        let fallback = DateFormatter()
        fallback.locale = Locale(identifier: "en_US_POSIX")
        fallback.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        parsedDate = fallback.date(from: rawDate)
    }
    guard let date = parsedDate else { return "DermatoMaroc" }
    let formatter = DateFormatter()
    formatter.locale = Locale.current
    formatter.dateStyle = .medium
    formatter.timeStyle = .none
    return formatter.string(from: date)
}
