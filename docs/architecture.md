# Architecture

Probabilistic intelligence, deterministic execution. Semantic judgment is
confined to typed results; everything around it is deterministic code with
explicit boundaries.

## Execution flow

```text
Blood application / CLI / showcase demo
  -> typed contract + state validation (state.blood)
  -> capability and authority preflight (engine.blood check_capabilities)
  -> decision engine (engine.blood build_request -> one wire request)
  -> System One request encoder (system_one.blood)
  -> injected transport (transport.blood: fixture files OR gated HTTPS)
  -> response decoder + typed normalization (system_one.blood -> results.blood)
  -> deterministic policy evaluation (policy.blood)
  -> accepted judgment OR rejection OR typed error
  -> optional redacted evidence recording (recording.blood)
  -> exhaustive application dispatch (demo modules)
```

## Modules

| Module | Responsibility |
|---|---|
| `system_one.blood` | pure wire DTOs, request encode/decode, error envelopes, canonical identities, model discovery decode |
| `transport.blood` | bounded transport boundary, validated endpoints, scripted transport with redacted capture, gated live adapter |
| `fixture_provider.blood` | provenance manifests, bounded path-safe loading, identity-matched fixture lookup |
| `state.blood` | bounded JSON Schema subset, PyJev-compatible `state_include` projection, bounded external schema loading |
| `recording.blood` | versioned JSONL evidence, deterministic record ids, offline replay, linked policy reevaluation |
| `contracts.blood` | TOML contract compiler, PyJev-compatible fingerprints (Noul/Choice/Score/Box/Bundle) |
| `results.blood` | typed results with strict distribution validation |
| `policy.blood` | inclusive policies, atomic bundle disposition with per-child diagnostics |
| `engine.blood` | capability preflight, wire evaluation, named judgments, request construction |
| `providers.blood` | legacy fake provider (unchanged semantics) |
| `cli.blood` | additive CLI, machine JSON, exit codes 0/1/2/3, live-adapter wiring |
| `image.blood` | image validation, box-to-pixel mapping, escaped self-contained SVG |
| `demo*.blood` | eight showcase demos plus shared demo helpers |
| `lib.blood` | public API surface documentation |

## Execution invariants

- One logical evaluation produces at most one transport request. Offline
  validation, replay, invalid state, missing capability and denied authority
  produce zero network calls.
- A bundle uses one request, never N hidden requests. Results map by question
  name; missing, extra, duplicate or wrong-kind results fail closed.
- No partial actionable result escapes a failed atomic bundle; rejected
  outcomes expose stable reason codes only.
- Transport failure, malformed response, policy rejection and application
  authority denial are distinguishable classes (see the security model).
- Secrets never enter fingerprints, identities, captures or records.

## Identity domains

| Identity | Covers | Excludes |
|---|---|---|
| Decision fingerprint (`decision_fingerprint`) | validated decision spec + schema | state, credentials, runtime bindings |
| Contract identity extras (`state_schema`, `state_include`) | documented separately | decision fingerprint |
| Canonical request identity | semantic request JSON (sorted keys, normalized numbers, assets by sha256) | transport concerns |
| Canonical state identity | semantic state JSON | everything else |
| Record id | semantic record body (minus volatile `recorded_at`) | timing |

Hashes are identity, not signatures and not tamper-proof evidence.

## Bundle semantics

- Children are primitives only (no nested bundles), names unique and nonempty,
  limit 255, no child `model` or `policy` overrides (pinned PyJev rules).
- A bundle-level `policy` binds to every child; applications may bind per-child
  policies through `evaluate_bundle_policy`.
- Bundle fingerprints follow pinned PyJev `decision_to_dict` semantics; 0.1.0
  fingerprints are untouched.
