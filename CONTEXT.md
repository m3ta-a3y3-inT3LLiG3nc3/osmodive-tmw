---
id: osmodive-tmw-1-context
title: "OsmoDive (osmodive-tmw-1) — Repo Context"
type: project
status: active
lane: 09-Project-Nexus
sensitivity: internal
created: 2026-12-24
updated: 2026-12-24
---

# CONTEXT — OsmoDive (`osmodive-tmw-1`)

- **Workspace:** `/Users/c0achm3ta/Documents/20-PROJECTS/OsmoDive/osmodive-tmw-1`
- **Vault Project Context:** [CONTEXT.md](file:///Users/c0achm3ta/M3TA-Vault/10-Projects/osmodive/CONTEXT.md)
- **Vault Rules:** [AGENTS.md](file:///Users/c0achm3ta/M3TA-Vault/AGENTS.md)
- **Skill:** [`osmodive-gesture-driver`](file:///Users/c0achm3ta/.agents/skills/osmodive-gesture-driver/SKILL.md)
- **Sibling Hardening Clone:** `/Users/c0achm3ta/Documents/20-PROJECTS/OsmoDive/osmodive-tmw` (`feat/m3ta-os-hardening`)
- **Upstream Clone:** `/Users/c0achm3ta/osmodive` (upstream reference; `osmodive-tmw-1` is now synced to v0.8.0 `2a13713` and is the active installed app source for `/Applications/OsmoDive.app`)

## Role in MetaOS

OsmoDive is the voice-controlled, AX-first macOS desktop controller and offline NVIDIA Parakeet MLX speech driver that complements **Hover (`hover-tmw`)** under **Qu3bii (`:9700`)**.

## Key Wiring Points

| Surface | Endpoint / Path | Purpose |
|---|---|---|
| Runtime Registry | `~/.m3ta-os/registry/agents.v2.json` (`runtimes.osmodive`) | Canonical MetaOS registration |
| Orchestrator | `qu3bii-brain` (`http://127.0.0.1:9700`) | Reports `value.osmodive` status |
| Local Model | `oMLX` (`http://127.0.0.1:8000/v1`) | First `.local` preset (`oMLX (M3ta-OS)`) |
| Approval Store | `QBAS` (`http://127.0.0.1:8765`) | L3+ gating & `QBASRequestDraft` target |
| Approval Inbox | `OpenFuse` (`http://127.0.0.1:8797/approvals-inbox`) | Visual-tap gate for T3/T4 |
| Speech Engine | `~/Library/Application Support/Dive/speech` | Offline Parakeet TDT 0.6B v2 (MLX) |
| Status Check | `Support/m3ta-status.sh` | Read-only preflight + service + wiring check |

## Local Verification Commands

- `swift test --scratch-path "${TMPDIR%/}/osmodive-tmw-1-build"`
- `Support/build-app` (outputs `.build/OsmoDive.app`; does not touch `/Applications/OsmoDive.app`)
- `Support/m3ta-status.sh`
