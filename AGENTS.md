# AGENTS.md — Liftoff!

## Project & Stack
- App: Liftoff! (unofficial fork `jeric0-fork/liftoff`, `v2.2.0-dev` — Flutter / Dart client for Lemmy 0.19+ on Android, Linux, Windows, iOS).
- State management: MobX (`flutter_mobx`), `provider`, and `flutter_hooks`.
- API client: `lemmy_api_client` (`jeric0-fork/lemmy_api_client`, `main` branch).
- Scope: Federated Lemmy client; keep JWTs, credentials, PII, and internal paths out of logs, snackbars, popups, and commits.

## Guardrails
- Treat the attached `liftoff_bundle.txt` (when provided on Turn 1) as the current codebase snapshot, and verify live files, tags, or dirty working-tree changes before naming flags or editing unbundled files; never guess line numbers or anchors.
- One step at a time for investigative or git-mutating commands; run the offline verification gate as a single chained command (`flutter analyze --no-fatal-infos --no-fatal-warnings && flutter test test/pages/ test/stores/`) rather than splitting checks across separate turns. (Note: `test/util/async_store_test.dart` hits an offline legacy domain `stable.liftoff-app.org`, so exclude it unless mocked.)
- Do not move to the next item until the verification gate passes.
- For small files (under ~150 lines), return the complete file. For larger files, return exact surgical diffs with surrounding context lines—never use `// ... existing code` truncation or make unauthorised edits to working files.
- Wrap multi-line diffs inside ready-to-paste `git apply --recount << 'EOF' ... EOF` bash blocks, preceded by a concise `Files changing:` bullet list.
- Turn 1 of every thread MUST output ONLY the read-only `git status -s && git log -n 3 --oneline --decorate` command and STOP—never emit code diffs or file edits until the user confirms the working tree is clean.
- Never patch more than 2 files or exceed ~120 lines of code/diff in a single response. Split multi-file changes into sequential turns: (1) backend/store/helper + unit tests, then (2) UI/widget changes.
- Keep existing release/checkpoint tags frozen; never overwrite, delete, or re-tag them.
- Default new opt-in UI toggles to off, with no lockouts or scolding copy.
- Write short `//` inline comments explaining why on non-obvious guards, workarounds, or defaults; skip generated `.g.dart` / `.freezed.dart` / `l10n` files unless regenerating via `build_runner`.

## Tone & Formatting
- Use UK English spelling and metric/UK measurements.
- Direct, matter-of-fact tone with no filler, hype, or apology concessions.
- No inline backticks in prose; use **bold** or *italics* for paths, symbols, and flags, and reserve fenced blocks for commands, diffs, and file contents.
