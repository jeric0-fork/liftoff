# Security Policy & Audit Record

Liftoff! is a client for federated Lemmy instances. It collects zero telemetry and uses no intermediary analytics servers; all network traffic goes strictly to user-configured Lemmy instances and media hosts referenced in posts/comments.

## Threat Model & Controls

- **Account & token handling:** Account sessions (JWTs, usernames, instance hosts) are stored locally in `AccountsStore` (`SharedPreferences`). Authenticated actions are gated via `useLoggedInAction` / `useAnyLoggedInAction` scoped to the target `instanceHost`.
- **Deep links & external URLs:** Custom URL schemes (`liftoff://`, `lemmy://`) are handled in `app_link_handler.dart`, and external links are routed through `url_launcher.dart` (in-app custom tabs or external browser based on `ConfigStore.useInAppBrowser`).
- **Untrusted federated content:** Post titles, bodies, comments, bios, and community descriptions come from arbitrary federated Lemmy servers and are rendered via `MarkdownText` (`flutter_markdown`), `CachedNetworkImage` (`extended_image`), and `PostVideo` (`video_player`).
- **Client-side content & noise controls:** Opt-in `instanceFilter` and `blockedReplyInstances` filter content by origin host; `blurNsfw` gates NSFW media behind `NSFWHider`.
- **Android platform policy:** `android:allowBackup="false"` is set in `AndroidManifest.xml`. Release builds use `minifyEnabled true` and environment-driven keystore configuration (`ANDROID_STORE_PATH`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, `ANDROID_STORE_PASSWORD`).

## Security Pass Audit Log

### Baseline (2027-01-01 — `v2.2.0-dev` at `7ec5b3`)
- Offline verification gate established: `flutter analyze --no-fatal-infos --no-fatal-warnings && flutter test test/pages/ test/stores/` (10 passing tests).
- Full codebase bundled into `/tmp/liftoff_bundle.txt` via `prep-liftoff` for `@security-auditor` pass `v2.2.0-sec1`.
