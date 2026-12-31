# BloodJev 0.2.0 release notes (proposed)

Status: **offline / fixture preview**. Not published or tagged; publishing
requires authorization.

## Summary

Native Blood decision library and CLI with a verified System One protocol codec
and eight executable offline showcases. Probabilistic intelligence,
deterministic execution: typed results feed deterministic code; model output is
never authority.

## Highlights

- Protocol: System One codec verified against the pinned OpenAPI 0.2.0 schema
  offline (request/response/error envelopes, assets, model discovery).
- Contracts: Noul, Choice, Score, Box and mixed named bundles with
  PyJev-v0.2.1-compatible fingerprints (upstream goldens verified).
- Execution: one request per evaluation, fixture provider with provenance
  labels and exact identity matching, fail-closed typed errors.
- State: bounded JSON Schema subset and PyJev-compatible projection; excluded
  fields never reach a request.
- Evidence: deterministic JSONL records, offline replay, authorized policy
  reevaluation as linked records.
- Showcase: BloodGuard, BloodRouter, BloodVision, BloodUI, BloodAudit,
  BloodSearch, BloodSentinel, BloodReplay.

## Verification (Linux x86_64, Blood 0.0.28, 2026-12-30)

| Gate | Result |
|---|---|
| `blood check` | pass |
| `blood test --show-output` | 130/130 |
| `blood test --engine native` | 130/130 |
| `blood lint` | 0 findings |
| `blood build -o target/bloodjev` | pass |
| Full showcase loop | all cases exit 0 (or documented fail-closed reports) |

Evidence is recorded in Taskledger run-0002 (checks check-0001..check-0026,
changes change-0001..change-0052).

## Compatibility impact

- 0.1.0 CLI commands, JSON shapes, reason codes and exit codes preserved.
- 0.1.0 fingerprint fixtures unchanged; box/bundle acceptance now succeeds where
  it previously failed (one test assertion updated accordingly).
- `decide --provider fake` behavior unchanged.

## Security impact

- Live provider blocked (BJ-017 gate). See docs/security-model.md.
- Redaction, no-retry, single-request and fail-closed invariants enforced by
  tests.

## Remaining-risk register

| Risk | Impact | Mitigation / next step |
|---|---|---|
| Live TLS stack unaudited | Cannot claim production live support | taskledger `typesafe-live-security`: audited TLS selection or authority approval, full probe matrix, manual isolated live smoke test |
| JSON Schema subset | Schemas using `pattern`, `$ref`, composition are rejected | explicit rejection is fail-closed; extend only with audited engines |
| Multipart requests and `Asset.part` unsupported | Some upstream requests cannot be encoded | tracked in docs/system-one-conformance.md; inline base64 covers current demos |
| Fixture values are synthetic | Reports must never be read as model quality claims | provenance labels in every report and manifest |
| No separate-package example | Library consumption unverified outside this repo | depends on publishing; demos are the verified consumers |
| Box has no not-found outcome | Absence detection needs a companion Noul | documented pattern; BloodVision implements it |
| Evaluation-quality metrics (PyJev exit code 4) | Not comparable to PyJev dataset runs | out of scope for 0.2.0 |

## Not included

- Liquid provider parity (separate follow-up).
- Publication, tags, pushes and PRs (require authorization).
