---
module: mobile
title: Mobile
model: sonnet
trigger: "capacitor|react-native|cordova|(^|[^a-z])expo([^a-z]|$)|AndroidManifest[.]xml|Info[.]plist|pubspec[.]yaml|Podfile|[.](apk|aab|ipa)$"
---
# Module — Mobile

## Purpose
Verifies what ships inside a mobile app package and how the app behaves on the device: embedded secrets, deep links, local storage, WebViews, manifest and plist settings, permissions, signing keys and update mechanisms. Anyone can unpack an APK or IPA, so every secret and endpoint inside the package must be treated as public.

## Where to look
- `AndroidManifest.xml`, `build.gradle`, `Info.plist`, entitlements, `capacitor.config.*`, `app.json` / `app.config.*`, `pubspec.yaml`
- Bundled JS/Dart assets, `.env` files compiled into the app, `google-services.json`, `GoogleService-Info.plist`
- Deep link and URL scheme handlers (intent filters, universal links, `Linking`, `App.addListener`)
- Local storage code: AsyncStorage, SharedPreferences, UserDefaults, SQLite, Preferences plugin, secure-storage usage
- WebView usage and its settings
- Keystore, signing configs, CI release workflows
- Update mechanisms: OTA/code-push, remote config that downloads code

## Checks
- [ ] C-MB-01 Keys and endpoint addresses embedded in the package (readable after unpacking the APK/IPA)
- [ ] C-MB-02 Input validation in deep link and custom scheme handlers
- [ ] C-MB-03 Tokens and data stored in plain text on the device
- [ ] C-MB-04 WebView: JavaScript bridge, file access, loading arbitrary URLs
- [ ] C-MB-05 `AndroidManifest`: exported components, `debuggable`, `allowBackup`, cleartext traffic
- [ ] C-MB-06 Are the requested permissions necessary; consistency with the store data-safety declaration
- [ ] C-MB-07 Is the signing key or keystore password in the repository
- [ ] C-MB-08 Update mechanism (remote code loading) and its integrity
- [ ] C-MB-09 Is TLS enforced and certificate validation left intact (no trust-all code, no disabled ATS, no `NSAllowsArbitraryLoads` without need)
- [ ] C-MB-10 Does the app rely on client-side checks for entitlements, purchases, root/jailbreak or premium status that the backend does not re-verify
- [ ] C-MB-11 Do logs, crash reporters, analytics and screenshots/app-switcher snapshots leak tokens or personal data
- [ ] C-MB-12 Are third-party API keys in the package scoped (restricted to the app's bundle ID/package name and to the needed APIs)

## Suspicious patterns
- `\b(AIza[0-9A-Za-z_-]{20,}|sk_live_[0-9A-Za-z]+|apiKey|API_KEY|SECRET)`
- `android:(debuggable|allowBackup|usesCleartextTraffic|exported)="true"`
- `\b(AsyncStorage|SharedPreferences|UserDefaults|localStorage)[.A-Za-z]*(setItem|put|set)[A-Za-z]*\(.*(token|password|secret|session)`
- `\b(addJavascriptInterface|setJavaScriptEnabled|setAllowFileAccess|allowUniversalAccessFromFileURLs|javaScriptEnabled|onShouldStartLoadWithRequest)\b`
- `\b(NSAllowsArbitraryLoads|TrustAllCerts|trustAllCertificates|rejectUnauthorized: ?false|badCertificateCallback)\b`
- `\b(storePassword|keyPassword|keystore[A-Za-z_]*Password)\s*[=:]`
- `\b(codePush|CodePush|expo-updates|downloadAndRun|DexClassLoader|server\.url)\b`
- `\b(Linking\.(addEventListener|getInitialURL)|intent-filter|App\.addListener\(.appUrlOpen|handleOpenURL)`

## Live checks
- Static only for the app package itself: do not install, run or decompile anything beyond reading files already in the repository.
- If a backend URL is embedded and the user confirmed the site address, request it once without credentials (GET/HEAD) and record the status code only.
- Do not attempt to call the backend with keys found in the package beyond a single status-code check the user approved.

## Not a finding
- Public client identifiers by design: Firebase web/app config, Google Maps keys that are restricted to the app, analytics write keys, Sentry DSNs
- `debuggable`, cleartext traffic or `localhost` server URLs confined to a debug build type or a development config
- `allowBackup="true"` when the app stores no sensitive data locally (mention as info at most)
- Exported components that are required (launcher activity, intentional deep link entry) and validate their input
- Tokens stored via Keychain/Keystore-backed secure storage
