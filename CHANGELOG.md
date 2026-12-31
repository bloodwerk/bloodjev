# Changelog

All notable changes to BloodJev are documented here. The proposed 0.2.0 notes
with the remaining-risk register live in
[docs/release-notes-0.2.0.md](docs/release-notes-0.2.0.md). Nothing is published
or tagged without authorization.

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
