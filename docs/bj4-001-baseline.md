# BJ4-001 baseline and inventory

Date: 2027-01-02. Platform: Linux x86_64 (WSL), glibc. No baseline command
failed. The untouched user-provided `bloodjev-v0.4.0-implementation-brief.md`
and its Windows Zone.Identifier are untracked.

## Pins and working tree

| Item | Value |
|---|---|
| Repository HEAD | `333b077e531b6fa570f8d44f62804c3ae512631c3faae529a46f838fd31bb1fe` |
| Toolchain | `blood 0.0.30 (#b47e811c, store vintage #0a10e4f8)` |
| Workspace pin | `0.0.30` (`workspace.blood`); `toml` locked to `refs/tags/v0.0.30`, commit `c28f09053cb2` |
| Manifest | package `bloodjev` `0.3.0` (prerelease target v0.4.0; not bumped while gates are blocked) |
| Capabilities | `bloodjev` library: deps `toml`, `tls` (`.Fs`), `tls.awslc` (`.Fs, .Random`, `allow_ffi: true`); `cli_app` (`bloodjev_cli`): Host entry providing Threads + `tls.awslc` layers |
| BJ-017 gate | closed: `TypesafeTransport.security_gate_passed` false on all product paths |
| Persistent credential store | `ProtectedFileUnavailable`; environment `BLOODJEV_API_KEY` is the only live source |
| Existing task records | task-0004 `bloodjev-v030` (done); task-0003 `typesafe-live-security` (live gate owner) |

## Baseline commands

Executed through Taskledger `taskledger implement command` (task-0006):

| Command | Result | Check |
|---|---|---|
| `blood check` | `ok: check` | check-0001 |
| `blood test --show-output` | 240/240 passed, 0 failed, 0 skipped | check-0002 |
| `blood test --engine native --show-output` | 240/240 passed, 0 failed, 0 skipped | check-0003 |
| `blood lint` | exit 0; advice only in vendored `tls` / `tls.awslc` | check-0004 |
| `blood build bloodjev.main -o ./target/bloodjev` | ok (entry later split to `bloodjev_cli.main` for 0.0.30 library consumption) | check-0005 |
| `./target/bloodjev doctor` | exit 0, `live_checked:false`, reports blocked typesafe and unavailable store | check-0006 |
| `./target/bloodjev demo list` | exit 0, eight demos | check-0007 |

No regression claim is made for other platforms or live behavior.

## Command-to-policy boundary map

| CLI command | Handler | Credential path | Transport | Policy boundary |
|---|---|---|---|---|
| validate, compile, help | `cli/dispatch.blood` / `cli/main.blood` | none | none | contract parser/fingerprint only |
| provider-info | `cli/render.blood` | none | none | local metadata |
| decide fake/fixture | `cli/decide.blood` | none | fake engine or fixture provider | deterministic policy; rejection omits values |
| decide typesafe | `cli/decision.blood` | gated `typesafe_send` | closed gate | exit 2 before network/key |
| replay | `cli/replay.blood` | none | none | fingerprint check, offline replay |
| demo / demo run / demo list | `cli/demo.blood`, `src/demo.blood`, `apps/*` | gated send on live | fixture offline; live closed | app-owned deterministic authority |
| playground | `cli/playground.blood` | gated send on live | scripted offline; live closed | explicit `:execute`; upload consent |
| ask/classify/score/locate | `cli/quick.blood` | gated send on live | fake default; live closed | ungated fake result |
| models list | `cli/quick.blood` | gated send on live | offline catalog; live closed | no implicit discovery |
| auth login/status/test/verify/logout | `cli/admin.blood`, `src/auth/` | preflight/env/local status | none | login blocked before key read |
| config, profile | `cli/admin.blood`, `src/config/` | no secrets in config | none | strict schema, atomic config |
| doctor | `cli/admin.blood` | env presence only | none unless explicit `--live` | local checks; live blocked |
| init | `cli/admin.blood` | none | none | nonsecret starter only |

SDK consumers use `src/client.blood` (`JevClient`) and share `build_request`,
codec, normalization, policy and evidence. CLI/apps do not duplicate codecs.

## Capability and dependency inventory

- Direct deps: `toml` (catalog, pure), `tls` (vendored path, `.Fs`), `tls.awslc` (vendored path, `.Fs, .Random`, `allow_ffi`).
- CLI entry provides `std.sys.Threads.Live, tls.awslc.Sys, tls.awslc.Live` and runs under `std.sys.Host`.
- No OS keyring package in `blood pkg search`; `http` package conflicts with the vendored workspace member `tls` (`blood pkg add http --dry-run`) and requires Process/Scheduler capabilities. A hand-written listener requires `std.sys.Libc` FFI, which is not approved. Studio therefore has a documented fallback.
- No new FFI, runtime dependency or capability was added by the analysis.

## Stale documentation and discrepancies found

1. README, CI, package/installation, compatibility, conformance and vendored
   provenance prose still cite Blood 0.0.28 and task counts 238/240.
2. `docs/activation-plan.md` says phase 2 is 5 provider calls and separately
   includes the consumer check; the BJ4 budget table totals 6 for phase 2 and
   8 overall (phase 1 = 2). This is reconciled in the updated plan.
3. Docs describe `auth verify` in the brief while the CLI exposes `auth test`;
   `verify` is accepted as an alias without removing `test`.
4. README claims no registry install; `blood 0.0.30` still exposes no publish
   command, so the blocker remains.
5. Playground docs describe the web UI as an out-of-scope follow-up; Studio is
   now explicitly tracked as blocked with a tested terminal fallback.

## Requirement traceability

| Requirement | Implementation | Evidence |
|---|---|---|
| BJ4-001 | this document | checks check-0001..check-0007 |
| BJ4-002 | `src/auth/`, `cli/admin.blood`, `docs/credentials.md`, `docs/bj4-002-credentials-decision.md` | auth tests, filesystem/permission tests, secret scan |
| BJ4-003 | `src/transport/`, `docs/activation-plan.md`, `docs/transport-backend-adr.md`, `docs/system-one-conformance.md` | local TLS matrix, live checks self-skip; live evidence blocked |
| BJ4-004 | `src/client.blood`, `cli/quick.blood`, `cli/admin.blood` | SDK/CLI tests, offline smoke |
| BJ4-005 | `apps/`, `src/demo.blood`, `cli/showcase.blood`, `docs/showcase.md` | app tests, showcase runner tests; live demo budget blocked |
| BJ4-006 | `docs/studio.md`, `cli/admin.blood`, `cli/playground.blood` | Studio blocker command and playground tests |
| BJ4-007 | `docs/package-installation.md`, `README.md`, `docs/troubleshooting.md`, `.github/workflows/ci.yml` | external consumer probe, scripts |
| BJ4-008 | `.github/workflows/ci.yml`, `scripts/`, test suites | both engines, lint, build, secret scan |
| BJ4-009 | `docs/release-notes-0.4.0.md`, `docs/handoff.md`, `README.md` | final report and validation records |
