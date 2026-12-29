# DermatoMaroc iOS — Hybrid SwiftUI App

DermatoMaroc is an iPhone/iPad application built with SwiftUI and WKWebView. It keeps the existing medical website as the source of truth while adding native iOS navigation, article discovery, search and saved references.

## What's included in version 2.0

- Native five-tab interface: Home, Search, Images, Saved and More.
- Native home screen with featured navigation and latest articles loaded from the WordPress REST API.
- Search of published WordPress posts, with a fallback to the website search if the REST API is unavailable.
- Local bookmarks stored on the device using `UserDefaults`, with a privacy manifest declaring the app-only use reason.
- Native image-bank and topographic dermatology entry points, with original website content opened in an embedded browser.
- Embedded `WKWebView` for article details and all existing website pages, including persistent cookies, swipe navigation, pull-to-refresh, JavaScript dialogs, external-link handoff and WebKit process recovery.
- Offline status banner. Saved articles remain visible offline; live website content requires a connection.
- Existing XcodeGen, GitHub Actions and Codemagic cloud-build setup retained.

## Architecture

- **SwiftUI** owns the app shell, tabs, home screen, search, bookmarks and settings/navigation.
- **WordPress REST API** supplies the latest posts, search results and featured images.
- **WKWebView** displays the original DermatoMaroc pages. This avoids duplicating the site's medical content and allows editorial updates to remain on the website.
- **UserDefaults** stores article bookmarks locally on each device. Bookmarks are not synced between devices in this version.

The app uses the public WordPress REST endpoint at `https://dermatomaroc.com/wp-json/wp/v2/posts`. If the site's REST API is disabled or temporarily unavailable, the app still provides the native navigation and opens the full website for browsing.

## Build from Windows using GitHub Actions

1. Push this project to the `main` branch of your GitHub repository.
2. Open **Actions** and select **Build DermatoMaroc iOS**.
3. The normal push workflow produces an unsigned iOS archive and packages it as `DermatoMaroc-unsigned.ipa`.
4. Download the `DermatoMaroc-unsigned-ipa` artifact. Use a signing tool and an Apple ID/developer account to sign before installing it on a device.

### TestFlight / App Store build

Run the workflow manually and select `appstore`. Configure these repository secrets first:

- `APPLE_CERT_BASE64`
- `APPLE_CERT_PASSWORD`
- `APPLE_PROVISIONING_PROFILE_BASE64`
- `APPLE_TEAM_ID`

For automatic TestFlight upload, also configure:

- `APP_STORE_CONNECT_API_KEY_ID`
- `APP_STORE_CONNECT_ISSUER_ID`
- `APP_STORE_CONNECT_PRIVATE_KEY`

The TestFlight upload step safely skips itself when the optional App Store Connect API secrets are absent. The signed build still requires the Apple signing secrets above.

## Build using Codemagic

The existing `codemagic.yaml` contains two workflows:

- `ios-unsigned`: creates an unsigned IPA.
- `ios-appstore`: signs and submits a build to TestFlight using a configured App Store Connect integration.

## Build on a Mac

```bash
brew install xcodegen
xcodegen generate
open DermatoMaroc.xcodeproj
```

Select your Apple development team under **Signing & Capabilities**, then build and run in Xcode.

## Project settings

- Website URL and brand colors: `DermatoMaroc/Config/AppConfig.swift`
- WordPress API and saved bookmarks: `DermatoMaroc/Services/WordPressService.swift`
- Native screens: `DermatoMaroc/Views/NativeScreens.swift`
- Main tab shell: `DermatoMaroc/Views/ContentView.swift`
- Embedded web browser: `DermatoMaroc/Views/WebBrowserView.swift` and `DermatoMaroc/WebView/`
- Bundle ID and iOS deployment target: `project.yml`

## Important product notes

- This version is an educational reference app, not a diagnostic device or clinical decision-support system.
- Favorites are stored locally and are not backed up or synchronized by a server.
- The REST API feed depends on the website exposing its public WordPress posts endpoint.
- Before App Store submission, test on real iPhones/iPads, review the website's mobile layout inside the browser, provide accurate privacy disclosures, and confirm that the native functionality satisfies Apple's minimum-functionality review requirements.
