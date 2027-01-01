# Handover: Liftoff!

## Current State

- **Repo & branch:** `jeric0-fork/liftoff` (`v2.2.0-dev` at `7ec5b3`, `/home/steve/dev/liftoff`).
- **APK output directory:** `/home/steve/dev/liftoff-apks/` (latest: `liftoff-v2.2.0.apk`).
- **Last verified gate:** `flutter analyze --no-fatal-infos --no-fatal-warnings && flutter test test/pages/ test/stores/` (0 analyzer errors, 10 passing tests; `test/util/async_store_test.dart` hits offline `stable.liftoff-app.org`).
- **Bundle helper:** `prep-liftoff` (`~/.local/bin/prep-liftoff`) packs `AGENTS.md`, `SECURITY.md`, `HANDOVER.md`, `README.md`, `PRIVACY_POLICY.md`, `pubspec.yaml`, `analysis_options.yaml`, `lib/`, `test/`, `android/`, and `scripts/` into `/tmp/liftoff_bundle.txt`.

## Non-Negotiable Working Rules

- Verify live files, tags, paths, and command output before proposing edits or commands; never guess anchors, symbols, or line numbers.
- Turn 1 of every thread MUST output ONLY the read-only `git status -s && git log -n 3 --oneline --decorate` command and STOP—never emit code diffs or file edits until the user confirms the working tree is clean.
- Never patch more than 2 files or exceed ~120 lines of code/diff in a single response.
- Format every implementation turn with a concise `Files changing:` bullet list above a single bash block containing ONLY `git apply --recount << 'EOF' ... EOF` and the verification gate.
- Keep existing tags frozen; never overwrite, delete, or re-tag them.
- UK English, direct matter-of-fact tone, no filler, no inline backticks in prose, no placeholder truncation.

## Immediate Next Step

- Run `@security-auditor` pass `v2.2.0-sec1` on `/tmp/liftoff_bundle.txt` across all 7 surfaces (secret/token storage & redaction, URI/deep-link/browser handling, untrusted remote content & media, file path/cache/gallery export, auth/write guards, Android manifest/Gradle/signing hardening, and lifecycle/async safety), tag `v2.2.0-sec1`, and rebuild the personal release APK.
