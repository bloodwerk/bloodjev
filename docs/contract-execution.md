# Contract execution guide

How a typed contract becomes a decision result. Every step is deterministic,
offline-capable and verified; the same pipeline serves fixtures, fakes and
(the gated) live provider.

## The pipeline

1. **Parse and compile** the TOML contract (`validate` / `compile`). Schema 1
   and 2 are supported; fingerprints match pinned PyJev v0.2.1 and do not
   change when execution-only fields change.
2. **Resolve the state**. States are JSON documents; BloodJev never infers
   missing state. `state_include` projections send only the selected paths.
3. **Encode one request** per decision or bundle (canonical JSON, stable key
   order). Bundles put every question in one request; there is never a
   fan-out.
4. **Execute** with the explicitly selected provider:
   - `--provider fake`: deterministic synthetic judgment (single decisions).
   - `--provider fixture --fixtures DIR`: exact canonical-request-identity
     match against provenance-labeled fixtures. A miss is a typed error, not a
     fallback.
   - `--provider typesafe`: the live API, blocked behind the BJ-017 gate in
     0.3.0.
5. **Normalize** wire answers into typed judgments (Noul/Choice/Score/Box).
   Malformed, inconsistent or wrong-kind answers fail closed; a score value
   must equal its distribution's expected level.
6. **Apply policy** (caller-owned): inclusive probability/confidence
   thresholds, stable rejection codes, atomic bundle disposition. Policy
   rejects judgment kinds it cannot judge (`.IncompatiblePolicy`).
7. **Render** one JSON object on stdout (machine commands) or a report.

## Executing a contract

```text
bloodjev validate contract.toml
bloodjev compile contract.toml
bloodjev decide contract.toml --provider fixture --decision NAME --state state.json --fixtures DIR
bloodjev decide contract.toml --provider fixture --decision NAME --state state.json --fixtures DIR --record records.jsonl
```

Exit codes: 0 accepted, 3 policy rejection, 2 usage/contract/capability
error, 1 execution failure. Rejections never echo actionable values.

## Bundles

A bundle decision is one request with named child questions. Any rejected
child rejects the bundle; diagnostics carry names and dispositions only, never
judgment values. See `examples/bundle/` for the SDK form.

## Determinism rules

- One provider call per evaluation. No retries, no fallback, no implicit
  model discovery.
- Model selection: explicit override, then contract model, then profile
  default. A conflicting explicit model is a typed `model-conflict` error,
  never a silent substitution.
- Identity: `decision_fingerprint` (contract) and canonical request/state
  identity digests are stable and credential-free.
