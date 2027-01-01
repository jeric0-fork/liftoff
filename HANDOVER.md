# Handover: Liftoff!

## Current State

- **Repo & branch:** `jeric0-fork/liftoff` (`v2.2.0-dev`, `/home/steve/dev/liftoff`).
- **Latest security checkpoint:** `89b531e` (annotated tag `v2.2.0-sec1` — URI/deep-link checks, log redaction, signing guard, and permissions).
- **Version:** `2.2.1+38` (`pubspec.yaml`, `CHANGELOG.md`, `README.md`, `SECURITY.md` synced).
- **APK output directory:** `/home/steve/dev/liftoff-apks/` (build `liftoff-v2.2.1.apk` from `prod` release).
- **Frozen tags:** `v2.2.0-sec1` (never overwrite, delete, or re-tag).
- **Last verified gate:** `flutter analyze --no-fatal-infos --no-fatal-warnings && flutter test test/pages/ test/stores/` (0 analyzer errors, 10 passing tests; `test/util/async_store_test.dart` hits offline `stable.liftoff-app.org`).

## Non-Negotiable Working Rules

- Verify live files, tags, paths, and command output before proposing edits or commands; never guess anchors, symbols, or line numbers.
- Turn 1 of every thread MUST output ONLY the read-only `git status -s && git log -n 3 --oneline --decorate` command and STOP—never emit code diffs or file edits until the user confirms the working tree is clean.
- Never patch more than 2 files or exceed ~120 lines of code/diff in a single response.
- Format every implementation turn with a concise `Files changing:` bullet list above a single bash block containing ONLY `git apply --recount << 'EOF' ... EOF` and the verification gate.
- Keep existing tags frozen; never overwrite, delete, or re-tag them.
- UK English, direct matter-of-fact tone, no filler, no inline backticks in prose, no placeholder truncation.

## Immediate Next Step

- Build signed `prod` release APK (`liftoff-v2.2.1.apk`) with `ANDROID_STORE_PATH` exported, tag `v2.2.1`, and push `v2.2.0-dev` + tags to `myfork`.
