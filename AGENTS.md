# Owl

Local macOS menu-bar metrics, process inspection, and anomaly alerts (Swift 6 tools, macOS 14+, Swift 5 mode, zero third-party SwiftPM deps).
Docs: [README](README.md) · [Architecture](docs/02-architecture.md) · [Detection](docs/04-detection-algorithms.md) · [Distribution](docs/06-distribution.md) · [Retrospective](Retrospective.md)

## Commands & Pitfalls

- If SourceKit fails under CLT, prefix Swift commands and commits with:

```sh
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer XCODE_DEFAULT_TOOLCHAIN_OVERRIDE=/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain
```

- Hooks (`bash scripts/setup-hooks.sh`): `.githooks/*` runs `scripts/pre-commit.sh` / `pre-push.sh`; need `swiftlint`, `gitleaks`, `jq`.
- Pre-commit shares `.build/owl-precommit-module-cache` (never symlink `.build`); verify coverage via `bash scripts/check-coverage.sh 90` after `swift test`.
- Bundling: `swift run Owl` runs unbundled; `bash scripts/build.sh --sign '<identity>'` builds signed `Owl.app`.

## Invariants

- Strictly local collection with no accounts or external services; unavailable hardware metrics degrade honestly.
- Preferences persist in `UserDefaults` (`com.nocoo.owl`); recent alerts live in process memory only and do not survive restart.
- Keep logic in `Sources/OwlCore` and `Sources/Owl` thin; retain Obj-C `Sources/HIDThermalBridge` for Apple Silicon temperatures.
- Convert `proc_taskinfo` Mach ticks via `mach_timebase_info`; `pti_total_user`/`pti_total_system` include live threads (never add `pti_threads_*`).
- Guard `UNUserNotificationCenter` when `Bundle.main.bundleIdentifier` is nil; unbundled SwiftPM executables crash without a bundle proxy.
- Signed bundles use `scripts/build.sh`; [DMG](scripts/package-dmg.sh) and [notarize](scripts/notarize.sh) require release auth (never claim SPM notarization).
- Preserve daily `com.nocoo.owl` `UserDefaults`; tests must use fresh preference suites and temp dirs (hardware tests read this Mac only).

## Quality Exceptions

Follows `system1-quality` ([quality-slots.yml](.github/workflows/quality-slots.yml), `quality / Z1: Gate` on `main`; no CD).

- `G2`: `N/A` (zero third-party SwiftPM deps); `L2`: `N/A` (not a Worker); `P1`: `N/A` (private executable); `L4 E2E`: `manual` (native menu-bar UI).
- `L1 Unit`: CI skips `EndToEnd`/hardware suites; `check-coverage.sh 90` checks 90% lines excl. `UI/`, `Tests/`, `L10n.swift`, `OwlApp*.swift` (95% `planned`).
