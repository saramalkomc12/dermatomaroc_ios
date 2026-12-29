# DermatoMaroc — Native iOS App (Swift / SwiftUI)

A lightweight, native iOS app wrapping **https://dermatomaroc.com** using `SwiftUI` and `WKWebView`, configured for **cloud iOS builds from Windows** (GitHub Actions & Codemagic) via [XcodeGen](https://github.com/yonaskolb/XcodeGen).

## Included Features
- **Native `WKWebView` shell** with swipe back/forward navigation gestures, cookie persistence, and inline media playback
- **Pull-to-refresh** (`UIRefreshControl`) directly on the web scroll view
- **Live offline detection** (`NWPathMonitor`) with an offline banner, full-screen offline/error fallback screen, and automatic reload when connection returns
- **Native loading experience** with a branded initial splash overlay and slim top navigation progress bar
- **Smart link handling**: keeps `dermatomaroc.com` pages in-app, opens external links in Safari, and hands `tel:`, `mailto:`, `sms:`, and `whatsapp:` links to iOS
- **JavaScript dialogs** (`alert`, `confirm`, `prompt`) rendered with native `UIAlertController`
- **WebKit crash recovery**: automatically reloads if iOS purges the WebKit process in the background

---

## Build on Windows (No Mac Required)

### Option 1: GitHub Actions (Free Unsigned `.ipa` in ~3 minutes)
1. Create a new repository on GitHub (e.g., `dermatomaroc-ios`).
2. Push this folder from PowerShell:
   ```powershell
   cd "DermatoMaroc-iOS"
   git init -b main
   git add .
   git commit -m "Initial DermatoMaroc iOS app"
   git remote add origin https://github.com/<your-username>/dermatomaroc-ios.git
   git push -u origin main
   ```
3. Open your GitHub repository → **Actions** tab → click the latest **Build DermatoMaroc iOS** workflow run.
4. Download **`DermatoMaroc-unsigned-ipa`** from the **Artifacts** section and unzip it to get `DermatoMaroc-unsigned.ipa`.

#### Install the Unsigned `.ipa` on Your iPhone (Free Apple ID)
- Use **[Sideloadly](https://sideloadly.io/)** or **[AltStore](https://altstore.io/)** on Windows:
  1. Connect your iPhone to your Windows PC via USB.
  2. Open Sideloadly, drag `DermatoMaroc-unsigned.ipa` in, sign in with your Apple ID, and click **Start**.
  3. On your iPhone, go to **Settings → General → VPN & Device Management**, tap your Apple ID, and tap **Trust**.

> *Note: Free Apple ID sideloaded apps expire every 7 days unless refreshed (AltStore refreshes automatically over Wi-Fi) or signed with a paid Apple Developer account (\$99/year).*

---

### Option 2: TestFlight / App Store (Paid Apple Developer Account)
You can publish directly from Windows using either **Codemagic** (easiest) or **GitHub Actions**:

- **With Codemagic (`codemagic.yaml` included):**
  1. Connect your GitHub repo at [codemagic.io](https://codemagic.io).
  2. Connect your App Store Connect API key under **Teams → Integrations**.
  3. Update `com.dermatomaroc.app` in `project.yml` and `codemagic.yaml` to match your registered Bundle ID in Apple Developer Portal.
  4. Run the **`ios-appstore`** workflow — Codemagic signs the build and pushes it straight to TestFlight.

- **With GitHub Actions:**
  1. Add these repository secrets in GitHub (**Settings → Secrets and variables → Actions**):
     - `APPLE_CERT_BASE64` (base64-encoded `.p12` Apple Distribution certificate)
     - `APPLE_CERT_PASSWORD`
     - `APPLE_PROVISIONING_PROFILE_BASE64` (base64-encoded App Store `.mobileprovision`)
     - `APPLE_TEAM_ID`
     - *(Optional for auto-upload)* `APP_STORE_CONNECT_API_KEY_ID`, `APP_STORE_CONNECT_ISSUER_ID`, `APP_STORE_CONNECT_PRIVATE_KEY`
  2. Go to **Actions → Build DermatoMaroc iOS → Run workflow** and select **`appstore`**.

---

### Option 3: Build on a Mac with Xcode
```bash
brew install xcodegen
xcodegen generate
open DermatoMaroc.xcodeproj
```
Select your Team under **Signing & Capabilities** and press **Run (`⌘R`)**.

---

## Customization
- **Website URL, Allowed Domains, Brand Colors:** Edit `DermatoMaroc/Config/AppConfig.swift`
- **App Icon:** Replace `DermatoMaroc/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png` with any **1024×1024 opaque PNG** (no transparency)
- **Bundle ID / Version:** Edit `project.yml` (`PRODUCT_BUNDLE_IDENTIFIER`, `MARKETING_VERSION`, `CURRENT_PROJECT_VERSION`)
