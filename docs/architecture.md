# Architecture

Probabilistic intelligence, deterministic execution. Semantic judgment is
confined to typed results; everything around it is deterministic code with
explicit boundaries.

## Execution flow

```text
Blood application / CLI / showcase demo
  -> typed contract + state validation (src/contracts + src/state modules)
  -> capability and authority preflight (src/engine.blood check_capabilities)
  -> decision engine (src/engine.blood build_request -> one wire request)
  -> System One request encoder (src/protocol/system_one/encode.blood)
  -> injected transport (src/transport.blood: fixture files OR gated HTTPS)
  -> response decoder + typed normalization (src/protocol/system_one/decode.blood + normalize.blood -> src/results.blood)
  -> deterministic policy evaluation (src/policy.blood)
  -> accepted judgment OR rejection OR typed error
  -> optional redacted evidence recording (src/evidence modules)
  -> exhaustive application dispatch (demo modules)
```

## Modules

| Module | Responsibility |
|---|---|
| `src/protocol/system_one/` | pure wire DTOs, request encode/decode, error envelopes, canonical identities, model discovery decode and typed normalization |
| `src/transport.blood` | bounded transport boundary, validated endpoints, scripted transport with redacted capture, gated live adapter |
| `src/fixture_provider.blood` | provenance manifests, bounded path-safe loading, identity-matched fixture lookup |
| `src/state/` | bounded JSON Schema subset, PyJev-compatible `state_include` projection, bounded external schema loading |
| `src/evidence/` | versioned JSONL evidence, deterministic record ids, bounded persistence, offline replay, linked policy reevaluation |
| `src/contracts/` | TOML contract types and parser, PyJev-compatible fingerprints (Noul/Choice/Score/Box/Bundle) |
| `src/results.blood` | typed results with strict distribution validation |
| `src/policy.blood` | inclusive policies, atomic bundle disposition with per-child diagnostics |
| `src/engine.blood` | capability preflight, wire evaluation, named judgments, request construction |
| `src/providers.blood` | legacy fake provider (unchanged semantics) |
| `src/image.blood` | image validation, box-to-pixel mapping, escaped self-contained SVG |
| `cli/` | request types and parsing, machine JSON rendering, command dispatch, bounded input/output, the terminal playground and the `cli/main.blood` entry point |
| `src/client.blood` | `JevClient` SDK facade: profiles, injected transports, explicit model discovery, typed primitives and contract/bundle evaluation |
| `src/config/` | versioned profile schema, strict resolution, atomic config operations |
| `src/auth/` | redacted secret abstraction, memory store, login lifecycle, fail-closed persistent storage |
| `src/transport/https.blood` | verified bounded HTTPS/1.1 client over `std.sys.Net` + sans-I/O `tls.Tls` (single origin, no redirects/retries/proxies, bounded framing, cancellation) |
| `src/transport/live_checks.blood` | opt-in budgeted live checks with redacted evidence recording |
| `apps/*/main.blood` | eight applications with real-input modes and canned cases; shared helpers are in `src/demo.blood` |
| `examples/` | six minimal SDK consumers with READMEs, samples and tests |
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
