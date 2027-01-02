# BloodJev v0.4.0 final handoff (BJ4-009)

Status: **prerelease source draft, not published or tagged.** Baseline commit
`333b077e531b6fa570f8d44f62804c3ae512631c3faae529a46f838fd31bb1fe`;
changes remain uncommitted at handoff. Toolchain: Blood 0.0.30 on Linux
x86_64/glibc. No live provider call was made (0 calls in both phases and in
showcases). Architectural decision: CLI entry moved to `cli_app`
(`bloodjev_cli.main`) so the `bloodjev` library package contains no
host/FFI-providing main and remains consumable by external packages on Blood
0.0.30; external consumer probe passed from an unrelated cwd.

## 1. Requirement-by-requirement status

| Requirement | Status | What changed / evidence |
|---|---|---|
| BJ4-001 baseline | done, offline verified | [docs/bj4-001-baseline.md](bj4-001-baseline.md); checks check-0001..check-0007 (240/240 baseline) |
| BJ4-002 persistent credentials | **blocked** pending backend/capability approval; resolver and local auth CLI done, offline verified | [docs/bj4-002-credentials-decision.md](bj4-002-credentials-decision.md), `src/auth/`, `cli/admin.blood`; no secret in config/argv/logs/artifacts; login preflight still blocks before key read |
| BJ4-003 transport/activation | transport audit continued, local matrix passing; live verification and activation **blocked** | `src/transport/`, [docs/transport-backend-adr.md](transport-backend-adr.md), [docs/activation-plan.md](activation-plan.md), [docs/system-one-conformance.md](system-one-conformance.md); budget reconciled to 8 calls |
| BJ4-004 SDK/CLI DX | done, offline verified | score capability aligned to 10, profile timeout/origin propagated, local doctor diagnostics + remediation, `auth verify` alias; explicit live remains fail-closed |
| BJ4-005 eight show case journeys | fixture/documentation/policy done, offline verified; live app verification **blocked** (separate budget absent) | `apps/*`, `showcase` runner (8 apps, provider_calls 0), per-app READMEs/tests/goldens preserved |
| BJ4-006 Studio | browser server **blocked**; terminal fallback done and tested | [docs/studio.md](studio.md), `studio` blocker command, playground `:status` and offline `:validate`; HTTP probe recorded |
| BJ4-007 packaging/onboarding | Linux offline verified; publication **blocked** | [docs/package-installation.md](package-installation.md), README quickstart, troubleshooting, CI updated to 0.0.30 |
| BJ4-008 verification/CI | done, offline verified | both engines, check, lint, build, showcase, secret scan, artifact inspection; no live CI |
| BJ4-009 docs/release | this handoff + [docs/release-notes-0.4.0.md](release-notes-0.4.0.md); manifest version not bumped | docs reconciled, blockers visible, rollback documented |

## 2. Commands, exit codes and counts

Final verification commands and exact results are recorded through Taskledger
task-0006 checks after the last source change:

- `blood check` -> `ok: check`, exit 0.
- `blood test --show-output` -> 247/247 passed, exit 0.
- `blood test --engine native --show-output` -> 247/247 passed, exit 0.
- `blood lint` -> exit 0, advice only in vendored upstream trees.
- `blood build bloodjev_cli.main -o ./target/bloodjev` -> exit 0.
- `./target/bloodjev doctor` -> exit 0 without network unless `--live`
  (which is blocked, exit 1).
- `./target/bloodjev showcase` -> exit 0, eight ok, `provider_calls: 0`.
- `./target/bloodjev studio` -> exit 2, documented blocker.
- `./scripts/secret-scan.sh` -> reviewed synthetic baseline only, exit 0.
- `./scripts/inspect-dist.sh` -> no secrets/config/artifacts/target in archive, exit 0.
- Live checks: skipped because `BLOODJEV_API_KEY` is unset; 0 provider calls.
  Skips are not counted as passes.

## 3. Credential backend and threat model

Environment-only (`BLOODJEV_API_KEY`) is the current source; persistent storage
is blocked pending explicit approval. Ordered contract: explicit > environment
> profile stored, with selected-source validation and no fallback on invalid
values. OS keyring has no Blood package; protected-file needs ownership/
no-follow capabilities (Libc/native FFI) and remains a design only. See
[docs/bj4-002-credentials-decision.md](bj4-002-credentials-decision.md).
`Secret` has no Show/JSON; no guaranteed zeroization claim; permissions are
not encryption; same-user processes remain in the threat boundary.

## 4. Live gate and approvals

BJ-017 remains **closed/NOT PASSED**. No new approval reference exists for
credential backend, local import decoupling, live phase 1/2, permanent
activation, live showcase budgets or publication. Required approvals remain:
credential backend capabilities and local import policy; phase 1 budget and key
via approved channel; phase 2 budget after phase 1 review; permanent
activation after evidence/security review; live demo budget; optional Studio
runtime dependency and artifact publication.

## 5. Provider calls and unresolved failures

| Activity | Attempted calls | Status |
|---|---:|---|
| Baseline/offline tests | 0 | no live contact |
| Live check phase 1 | 0 | blocked; no approval/key |
| Live check phase 2 | 0 | blocked; separate approval needed |
| Live showcases | 0 | blocked by closed gate |
| Registry publication | 0 | blocked; no publish command |

No unresolved test failure is hidden; all offline tests pass. Blocked issues
are listed above.

## 6. Copy-paste onboarding (offline)

```sh
git clone <repository> bloodjev && cd bloodjev
blood check
blood test --show-output
blood test --engine native --show-output
blood lint
blood build bloodjev_cli.main -o ./target/bloodjev
./target/bloodjev doctor
./target/bloodjev ask --question "Is this a billing issue?" --context "My invoice is wrong."
./target/bloodjev showcase
./target/bloodjev demo run bloodguard --case safe-read --provider fixture
./target/bloodjev playground --provider script --input responses.jsonl
```

Credential setup requires approval; current documented environment path:

```sh
export BLOODJEV_API_KEY='<approved key injected outside transcripts>'
./target/bloodjev auth status --profile default
```

`auth login` remains blocked before key input.

## 7. Remaining blockers, limitations and rollback

- Persistent credential backend requires explicit approval and native
  capability decision; without it only environment credentials work.
- Live verification (phase 1 = 2, phase 2 = 6 calls, max 8) and permanent
  activation remain blocked; no production claim.
- Live showcase verification requires a separate per-app budget; live app
  invariants were tested through scripted transports only.
- Browser Studio needs an approved HTTP listener capability or explicit
  runtime dependency approval; terminal fallback is available.
- Registry publication remains blocked; only Linux x86_64/glibc is tested.
- Manifest version intentionally remains 0.3.0 prerelease until release
  criteria are met.
- Rollback: keep offline providers unchanged; re-close any future gate by
  reviewed code change if a security issue appears; disable a future
  credential backend without exposing or silently migrating secrets; preserve
  config compatibility and explicit user credential deletion. Never delete
  user credentials automatically.
