# Security Policy & Audit Record

Liftoff! is a client for federated Lemmy instances. It collects zero telemetry and uses no intermediary analytics servers; all network traffic goes strictly to user-configured Lemmy instances and media hosts referenced in posts/comments.

## Threat Model & Controls

- **Account & token handling:** Account sessions (JWTs, usernames, instance hosts) are stored locally in `AccountsStore` (`SharedPreferences`). Authenticated actions are gated via `useLoggedInAction` / `useAnyLoggedInAction` scoped to the target `instanceHost`.
- **Deep links & external URLs:** Custom URL schemes (`liftoff://`, `lemmy://`) are handled in `app_link_handler.dart`, and external links are routed through `url_launcher.dart` (in-app custom tabs or external browser based on `ConfigStore.useInAppBrowser`).
- **Untrusted federated content:** Post titles, bodies, comments, bios, and community descriptions come from arbitrary federated Lemmy servers and are rendered via `MarkdownText` (`flutter_markdown`), `CachedNetworkImage` (`extended_image`), and `PostVideo` (`video_player`).
- **Client-side content & noise controls:** Opt-in `instanceFilter` and `blockedReplyInstances` filter content by origin host; `blurNsfw` gates NSFW media behind `NSFWHider`.
- **Android platform policy:** `android:allowBackup="false"` is set in `AndroidManifest.xml`. Release builds use `minifyEnabled true` and environment-driven keystore configuration (`ANDROID_STORE_PATH`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, `ANDROID_STORE_PASSWORD`).

## Security Pass Audit Log

### v2.2.0-sec1 / v2.2.1 (2027-01-01 — commit `89b531e`)
- **URI & deep-link hardening:** Restricted `launchLink` to `http`/`https` schemes, guarded `context.mounted` in `_launchCustomTab`, scrubbed raw failed URLs from logs, moved `AppLinkHandler` stream listener into `useEffect` with `sub.cancel`, and enforced `liftoff`/`lemmy` schemes with trimmed host/target checks.
- **Log console redaction:** Scrubbed `Bearer` tokens, `auth=` query parameters, and JWT-shaped strings in `LogConsolePageStore.stringified()`.
- **Signing & storage permissions:** Required `ANDROID_STORE_PATH` on `prod` release builds in `android/app/build.gradle`, capped `WRITE_EXTERNAL_STORAGE` at `android:maxSdkVersion="28"`, and dropped unconditional `Permission.storage` requests on Android 13+.
- **Lifecycle & null-safety:** Added `context.mounted` guard in `CreatePostPage` send-delay timer and early `return` when `accountStore.hasNoAccount` in `SavedPage`.
- **Deferred:** Migrating JWT storage from `SharedPreferences` to `flutter_secure_storage` (kept separate to avoid native plugin dependency churn).
