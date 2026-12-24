# AGENTS.md — OsmoDive (`osmodive-tmw-1`) Project Rules

- **ICM Lane:** `09 Project Nexus`
- **Vault Home:** [CONTEXT.md](file:///Users/c0achm3ta/M3TA-Vault/10-Projects/osmodive/CONTEXT.md)
- **Vault Rules:** [AGENTS.md](file:///Users/c0achm3ta/M3TA-Vault/AGENTS.md)
- **Matching Skill:** [SKILL.md](file:///Users/c0achm3ta/.agents/skills/osmodive-gesture-driver/SKILL.md)
- **Active Branch:** `feat/m3ta-os-setup` (local-only; `upstream` tracks `https://github.com/shreyvaughn/osmodive.git`, `origin` tracks `https://github.com/m3ta-a3y3-inT3LLiG3nc3/osmodive-tmw.git`)

## Hard Guardrails

1. **Telemetry Off by Default:** `Analytics.defaultOptIn = false` and `Analytics.projectKey = ""` (both macOS Swift and Windows C#). Never re-enable PostHog ingestion by default.
2. **Local-First Model Preset:** `oMLX (M3ta-OS)` at `http://127.0.0.1:8000/v1` is the first `.local` preset in `ModelChoice.presets`. Never place Antigravity or Gemini CLI OAuth tokens into this app or external wrappers.
3. **`M3taGuard` Enforcement (`Sources/DiveCore/M3taGuard.swift`):**
   - Hard-blocks restricted MetaOS lanes/windows (`00-inbox`, `01-inbox`, `12-personal-command`, `life-ops`, `connie`, `40-people`, `50-private`, `50-records/daily`, `sessions-private`, `60-archive`, `c0ach-m3ta-local`, `keychain access`, `passwords`).
   - Classifies steps into `T0`–`T4` (`AuthorityTier`). `M3taGuard.requiresConfirmation(...)` forces human confirmation for `T3`/`T4` actions even when `asks == false`.
   - Builds secret-safe `QBASRequestDraft` objects (never copying typed text into summaries).
4. **Approval Gates (QBAS `:8765` + OpenFuse `:8797` + `Kingdom yes`):**
   - Do **not** overwrite `/Applications/OsmoDive.app` (`install.app`, L3 gate) without a fresh approved QBAS card and explicit `Kingdom yes`.
   - Do **not** `git push` (T3 gate) without explicit approval.
   - Do **not** call Orbit (standing HOLD).
   - Never modify `Updates.repository` in `Sources/DiveCore/Updates.swift` without updating `UpdateTests.swift` intentionally.

## Build, Test & Diagnostics

```bash
# Unit tests (isolated scratch path)
swift test --scratch-path "${TMPDIR%/}/osmodive-tmw-1-build"

# Local app bundle build (does NOT overwrite /Applications/OsmoDive.app)
Support/build-app

# Read-only MetaOS wiring and health check
Support/m3ta-status.sh
```
