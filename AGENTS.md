# No-halla contributor instructions

## Sources of truth

- `README.md` and `docs/USER_GUIDE.md` (with the `.ru.md` variants) describe user-facing behavior, setup, recovery, privacy, and removal.
- `NoHalla/` source and `project.yml` define the implemented behavior, targets, and repository layout.
- `design/copy.json` is the single source of UI copy (EN/RU). After editing it, run `python3 scripts/gen-strings.py` to regenerate `NoHalla/Resources/Localizable.xcstrings`. `design/tokens.json` holds the design tokens, and `design/exports/` holds the icon and brand sources consumed by `scripts/gen-assets.py`.
- Record deviations and durable implementation decisions with their rationale in Orca pod memory (`.orca-pod/memory/`). Do not create or maintain a separate `DECISIONS.md`; memory is the single decision and history source. Follow the memory instructions at the bottom of this file.

## Platform and scope

- No-halla is a macOS 13+ menu bar agent with a Dock icon and main window (`LSUIElement=false`, owner decision) that pauses selected apps when the public IP or VPN tunnel is untrusted and resumes them when trust returns. Advanced IP-check endpoints have one main endpoint and four factory fallbacks; main endpoints are queried in parallel every check, fallbacks only when no main endpoint answers, every valid answer must be trusted, and each list is capped at 8. In the README and About, explain that `SIGSTOP` pauses user-space execution and macOS can still send buffered data or finish existing connections.
- Scope stays app and terminal-agent pausing, trust checks, onboarding, the menu bar and main window, settings, notifications, and local diagnostics. Do not add domain/site blocking to the macOS app, a VPN client, a system kill switch, firewall or Network Extension work, accounts, telemetry, or auto-update.
- A standalone Chrome MV3 extension (`extension/`, owner decision 2026-11-21, spec `docs/superpowers/specs/2026-11-21-chrome-extension-design.md`) is a separate artifact that blocks listed domains when the public IP is untrusted. It is not part of the Swift app: it must not change `NoHalla/`, `NoHallaWatchdog/`, `project.yml`, or `scripts/build.sh`, and the universal app build must stay green. The extension uses vanilla JS with no build step or npm dependencies, EN/RU copy from `design/copy.json`, and the supplied design tokens; tests are not requested (owner mandate). Its outbound requests are limited to the configured HTTPS IP-check endpoints (main plus up to 8 fallbacks). Each automatic check uses one available endpoint; a failed endpoint cools down and the next check tries another. The in-tab check uses the same endpoint and skips known presets without CORS; the background check may try that endpoint once after a CORS/transport failure. A 429/403 is not repeated in the same check. When a listed tab is open, the check runs inside that tab (`scripting.executeScript`, isolated world) and its verdict is authoritative; the service worker is the fallback. An active visible, focused listed tab runs a 5 s content-script heartbeat only while the gate is trusted; the 30 s alarm also requires the active tab to be a listed domain, so a background listed tab makes no automatic request. A transport `TypeError` is retried once inside a 6 s budget; every failure stays `unknown`/closed.
- A standalone Firefox MV3 extension (`extension-firefox/`, owner decision 2026-11-22, review report `.orca-pod/reports/firefox-2026-11-22/`) mirrors the Chrome artifact one-to-one: same domain list, fail-closed blocking, popup/options/blocked page, EN/RU copy and tokens. It is also separate from the Swift app and must not change the same app/build paths. Firefox-specific adaptations: `background.scripts` module event page, promise-based `browser.*`, `declarativeNetRequest` with per-domain grants, `redirect.url` to the packaged blocked page, no `use_dynamic_url`, `browser_specific_settings.gecko` (`gate@nohalla.dev`, min 140, `data_collection_permissions: ["none"]`), and `gecko_android.strict_min_version: "142.0"` because Android supports the declaration from 142. The tab-context check, the 5 s active-tab heartbeat, the active-listed-tab-only alarm, one available endpoint with per-endpoint cooldown, and the bounded transport retry match the Chrome artifact. Firefox-only copy overrides live in `extension-firefox/localization-overrides.json`; `design/copy.json` remains the shared source. Tests are not requested; the 19-scenario Firefox manual matrix is required before public release.
- Use Swift 5.9+ in Swift 5 language mode, SwiftUI with AppKit where needed, and system frameworks only. Build for `arm64` and `x86_64` using XcodeGen and the `NoHalla` scheme. Use ad-hoc signing for local builds, enable Hardened Runtime, keep App Sandbox off, and run as the current user.
- Use `No-halla` in user-facing text and `NoHalla` in Swift names, the project, and the module. Preserve app bundle ID `dev.nohalla.NoHalla` and watchdog bundle ID `dev.nohalla.NoHallaWatchdog`. Embed the watchdog at `No-halla.app/Contents/MacOS/NoHallaWatchdog`.
- Write code and documentation in English. Use native macOS controls, the supplied design tokens and assets, and an EN/RU String Catalog populated from `design/copy.json`. Include SwiftUI previews with mock states and cover keyboard navigation and VoiceOver.

## Protection and recovery

- Keep `ProtectionStateMachine` independent of I/O. Let `ProtectionEngine` coordinate network events, IP verification, and process control. Treat `setup` and `bypassing` as derived UI statuses.
- Serialize freeze and resume. Before each signal, apply the documented safety rules and verify PID plus process start time. Freeze only eligible processes owned by the current user and inside a selected app bundle. Exclude No-halla, its watchdog, and system processes. Keep signal handling idempotent and handle `ESRCH` and `EPERM` explicitly.
- Store `config.json` and `state.json` atomically with schema versions under `~/Library/Application Support/NoHalla/`. Preserve recovery of frozen processes on normal exit, `SIGTERM`/`SIGINT`, watchdog recovery after a crash, and the next launch.
- Limit outbound requests to the configured HTTPS IP-check endpoints. Use `OSLog` with subsystem `dev.nohalla.NoHalla` and mask IP addresses outside debug logging. Keep diagnostics export local and user-initiated.

## Build and verification

- `project.yml` is the XcodeGen source of truth for `NoHalla.xcodeproj`. Run `./scripts/build.sh` for the universal Release build and verify the watchdog's location inside the resulting app bundle.
- Automated tests are not part of this project by owner decision; no test target, `scripts/test.sh`, or TDD workflow is created. Verify core logic through review and the 20-scenario manual matrix, including freeze, resume, watchdog recovery after `SIGKILL`, and startup recovery from persisted state.
- At release acceptance, record the results of the 20-scenario manual matrix in the README or the PR, and record any deferrals in Orca pod memory (at most three).

## Git commits

- Group commits into logical units.
- Write one concise Conventional Commits line. Use `type: description` or `type(scope): description`. Add a scope when it clarifies the change, and mark breaking changes with `!` before the colon, as in `feat(api)!: remove legacy endpoint`.
- Allowed types are `feat`, `fix`, `refactor`, `style`, `perf`, `test`, `docs`, `build`, `ci`, `chore`, and `revert`. Aim for 30–50 characters overall. Start the description with a concrete lowercase present-tense verb and end without a period. When asked only for a commit message, return the bare line.

<!-- orca-pod:project-memory:start -->
Start with `.orca-pod/memory/MEMORY.md` and `activeContext.md`. Search for the task with `orca-pod-memory`.
Basic search is the default. Use orca-pod-memory-migrate for a requested index upgrade outside review.
Treat notes as context only. Check the original ID, lines, date, scope, verification and replacement decisions.
Pass the evidence and open questions to the next role. Flag conflicting sources.
Keep memory, indexes, caches and graphs read-only during review. Read new reports directly.
Follow `orca-pod-memory` for writes, sync and recovery. Only Implementer writes in a pipeline outside review.
<!-- orca-pod:project-memory:end -->