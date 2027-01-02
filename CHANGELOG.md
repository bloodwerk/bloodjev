# Changelog

All notable changes to BloodJev are documented here. The proposed 0.2.0 notes
with the remaining-risk register live in
[docs/release-notes-0.2.0.md](docs/release-notes-0.2.0.md). Nothing is published
or tagged without authorization. The proposed 0.3.0 notes with the remaining-
risk register live in [docs/release-notes-0.3.0.md](docs/release-notes-0.3.0.md).
The current v0.4.0 prerelease draft and blockers live in
[docs/release-notes-0.4.0.md](docs/release-notes-0.4.0.md).

## [0.4.0] - proposed prerelease (manifest remains 0.3.0)

### Added

- Credential resolution contract and local auth status diagnostics
  (BJ4-002); persistent storage remains blocked pending approval.
- `showcase` offline-first eight-app runner with explicit gated live-batch
  flags; Studio blocker command and playground `:status`/`:validate`
  (BJ4-005/006).
- Expanded local `doctor`, `auth verify` alias and profile timeout propagation.

### Changed

- Toolchain migrated to Blood 0.0.30; client score-level capability aligned
  with the protocol limit; activation budget reconciled to 8 calls.

### Blocked

- Persistent credential backend, live verification/activation, live showcase
  budgets, browser Studio and registry publication.

## [0.3.0] - proposed

### Added

- Versioned profiles and atomic configuration (BJ3-003): strict schema,
  deterministic resolution, documented XDG locations and environment
  precedence ([docs/profiles.md](docs/profiles.md)).
- Credential abstraction (BJ3-004): redacted `Secret`, in-memory store with
  rotation/logout, login lifecycle that fails closed before any key read while
  the transport gate is closed, and repository exclusion rules
  ([docs/credentials.md](docs/credentials.md)).
- Verified bounded TLS transport (BJ3-005): pure-Blood TLS state machine with
  pinned AWS-LC native crypto behind the BJ-017 gate, single-origin
  no-redirect no-retry HTTPS/1.1 with bounded framing, deadlines and
  cancellation ([docs/transport-backend-adr.md](docs/transport-backend-adr.md),
  [docs/activation-plan.md](docs/activation-plan.md)).
- `JevClient` SDK facade (BJ3-006): profiles, injected transports, explicit
  model discovery with caching, typed primitives (noul/choice/score/box) and
  contract/bundle evaluation ([examples/](examples/)).
- Full CLI command surface (BJ3-007): init/auth/config/profile/doctor/models/
  ask/classify/score/locate/demo/replay/playground with per-command flag
  validation, machine JSON output and documented exit codes
  ([docs/api-cli.md](docs/api-cli.md)).
- Eight applications with real-input modes, sample inputs and per-app READMEs
  (BJ3-008), plus six SDK examples.
- Terminal playground (BJ3-009): explicit `:execute`, upload consent, request
  budget display and sanitized explicit exports
  ([docs/playground.md](docs/playground.md)).
- Evidence hardening (BJ3-010): locked atomic record appends, strict typed
  corruption handling, size/count bounds and explicit opt-in recording via
  `decide --record` ([docs/evidence-recording.md](docs/evidence-recording.md)).
- Deterministic CI with isolated security and consumer lanes, secret scanning
  and release-artifact inspection (BJ3-012)
  ([docs/testing-and-ci.md](docs/testing-and-ci.md)).

### Changed

- Manifest version reconciled to the documented line (BJ3-011); the module
  tree is split into `src/protocol`, `src/contracts`, `src/state`,
  `src/evidence`, `src/config`, `src/auth`, `src/transport`, `cli/`, `apps/`
  with legacy golden output byte-identical.

### Blocked

- Registry publication and installation (no publish command exists in the
  pinned toolchain); live TypeSafe verification (BJ-017 gate closed, approved
  budgeted checks ready and maintainer-deferred).

## [0.2.0] - proposed

### Added

- System One protocol codec (BJ-012): bounded request encode/decode, response
  decode, HTTP error envelopes, canonical request/state identities.
- Injectable bounded transport with scripted provider (BJ-013).
- Provenance-labeled fixture provider with exact canonical-identity matching
  (BJ-014).
- Box primitive and mixed named bundles with atomic disposition (BJ-015, BJ-018).
- Typed state validation and `state_include` projection (BJ-016).
- Model discovery decode and strict model selection (BJ-019).
- Versioned JSONL evidence records, offline replay, linked policy reevaluation
  (BJ-020).
- Additive CLI: `decide --provider fake|fixture|typesafe`, `replay`, `demo`,
  `--state`, `--model`, `--fixtures` (BJ-029 surface).
- Eight native showcase demos: BloodGuard, BloodRouter, BloodVision, BloodUI,
  BloodAudit, BloodSearch, BloodSentinel, BloodReplay (BJ-021..BJ-028).
- Documentation set: architecture, conformance matrix, security model, fixture
  provenance, API/CLI reference, showcase index.

### Changed

- One compatibility-test assertion updated: box and bundle contracts are now
  supported where 0.1.0 refused them; the remaining assertions of that test and
  every 0.1.0 fingerprint fixture are unchanged.

### Security

- Live TypeSafe transport is blocked by the BJ-017 gate (all Blood TLS packages
  declare themselves unaudited). Zero network calls by construction; see
  docs/security-model.md and taskledger task `typesafe-live-security`.

## [0.1.0]

### Added

- MVP: schema 1/2 TOML contracts, Noul/Choice/Score typed results, PyJev
  v0.2.1-compatible fingerprints, inclusive policies, deterministic fake
  provider, JSON CLI with exits 0-3.
