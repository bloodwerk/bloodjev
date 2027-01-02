# BloodJev 0.4.0 release notes (draft prerelease)

Status: **prerelease source draft, not published or tagged.** The manifest
version remains `0.3.0` because permanent live activation, live verification
evidence, persistent credential backend, approved live showcase budgets and
browser Studio are blocked. No production support, SLA or security guarantee
is claimed.

## What this iteration delivers

- **BJ4-001 baseline**: reproduced on Blood 0.0.30, 240/240 existing suite,
  command-to-policy map and traceability in
  [docs/bj4-001-baseline.md](bj4-001-baseline.md).
- **BJ4-002 credentials**: ordered resolver contract (explicit > environment >
  stored) with fail-closed validation, richer local-only `auth status`,
  `auth verify` alias, and the backend decision/threat model in
  [docs/bj4-002-credentials-decision.md](bj4-002-credentials-decision.md).
  Persistent storage remains blocked pending approval.
- **BJ4-003 transport**: 0.0.30 review, local TLS matrix retained, activation
  budget reconciled to 8 calls (phase 1 = 2, phase 2 = 6 including consumer),
  gate remains closed.
- **BJ4-004 developer experience**: client capabilities aligned to protocol
  limits (`max_score_levels: 10`), selected profile timeout/origin flow through
  `JevClient`, and local `doctor` reports platform, config path, profile,
  credential source, gate, provider readiness and remediation without network.
- **BJ4-005 showcase**: `bloodjev showcase` runs all eight fixture journeys
  offline with provenance and zero provider calls; live batch mode requires
  explicit `--budget` and `--consent` and stops while the gate is closed.
- **BJ4-006 Studio**: native HTTP probe documented in
  [docs/studio.md](studio.md); `studio` reports the blocker and terminal
  playground gains `:status` and offline `:validate`.
- **BJ4-007 packaging**: docs and CI updated to Blood 0.0.30; Linux
  x86_64/glibc remains the only supported claim; registry publication remains
  blocked (no publish command).
- **BJ4-008 verification**: added credential precedence, auth status
  redaction, doctor, showcase, Studio blocker, playground offline validation
  and client capability tests; existing suites/lint/build/secret scan retained.
- **BJ4-009 documentation**: baseline, credentials decision, Studio blocker,
  updated security/activation/docs and final handoff.

## Verification summary

Final counts are recorded in [docs/handoff.md](handoff.md) and Taskledger
task-0006. Offline tests use synthetic sentinels only; live checks self-skip
without `BLOODJEV_API_KEY` and no live call was made.

## Blocked / not met

1. Persistent credential storage (no approved backend/capabilities; login
   preflight remains closed).
2. Phase 1 and phase 2 live verification (no approval/key supplied; 0 calls).
3. Permanent BJ-017 activation (requires live evidence + security approval).
4. Live showcase budgets and live app verification (separate authorization
   absent; 0 calls).
5. Browser Studio (native listener capability blocked, see docs/studio.md).
6. Registry publication (toolchain has no publish command).
7. Manifest version bump to 0.4.0 (criteria not met; kept prerelease 0.3.0).

Rollback: keep offline providers unchanged; close any future live gate by a
reviewed code change; disable a future credential backend without exposing or
silently migrating secrets; preserve config compatibility and explicit user
credential deletion.
