---
goal: "Deliver the native BloodJev offline-preview MVP through BJ-011, preserving verified PyJev contract semantics and documenting unavailable live capabilities."
files:
  - "@package.blood"
  - "@src"
  - "@tests"
  - "@docs/compatibility.md"
  - "@docs/architecture.md"
  - "@README.md"
  - "@LICENSE"
  - "@.github/workflows"
test_commands:
  - "blood check"
  - "blood test --show-output"
  - "blood test --engine native --show-output"
  - "blood build bloodjev.main -o ./target/bloodjev"
expected_outputs:
  - "The pinned Blood toolchain checks and builds the native executable."
  - "Reached offline tests pass on the VM and native test engines."
  - "Provider capability failures occur before transport, and policy rejection exits 3 without exposing an actionable value."
  - "The compatibility and support documentation reports tested features and all remaining blockers."
acceptance_criteria:
  - id: ac-0001
    text: "BJ-001 records the exact Blood compiler and PyJev reference revisions, license findings, successful capability probe outcomes, inspected source paths, and a row-by-row compatibility matrix for all brief-required contract, result, policy, provider, record, and error semantics."
    mandatory: true
  - id: ac-0002
    text: "BJ-002 through BJ-004 provide a pinned, native Blood package that parses and validates supported PyJev schema 1 and schema 2 contracts offline and emits deterministic compiled output whose compatible fingerprints match upstream golden fixtures byte-for-byte; unsupported cases are rejected and documented."
    mandatory: true
  - id: ac-0003
    text: "BJ-003 through BJ-006 provide typed, validated Noul, Choice, and Score judgments, fail-closed normalization, a pure policy engine, and deterministic fake-provider execution with explicit selection and no hidden fallback or retry."
    mandatory: true
  - id: ac-0004
    text: "BJ-005 and BJ-007 preserve verified inclusive PyJev policy comparisons and rejection exit code 3, while rejected outcomes and CLI output do not expose an actionable value. Any resulting API difference is explicit in the compatibility matrix."
    mandatory: true
  - id: ac-0005
    text: "BJ-007 supplies offline validate and compile commands, local provider capability inspection, and fake-backed decision execution with documented stdout, stderr, JSON, argument-error, and exit-code behavior."
    mandatory: true
  - id: ac-0006
    text: "BJ-008 through BJ-010 advertise TypeSafe or Liquid live execution only when the native Blood transport, documented protocol, certificate validation, protocol fixtures, and security behavior are verified. Otherwise, each adapter is unavailable and its concrete blocker is recorded without a foreign-runtime or hidden fallback."
    mandatory: true
  - id: ac-0007
    text: "BJ-011 documents reproducible offline build and test commands, compatibility, security limitations, actual test outcomes, dependency and license decisions, supported platforms, and remaining blockers; the end-user runtime has no Python dependency."
    mandatory: true
todos:
  - id: plan-todo-0001
    text: "Create @docs/compatibility.md as the BJ-001 evidence record, including exact Blood/PyJev pins, capability-probe results, license/source paths, and statuses for every required compatibility row."
    mandatory: true
    validation_hint: "Verify the compiler probe commands and outcomes, upstream commit and tag, source paths, license headers, and each required compatibility-matrix row in @docs/compatibility.md."
    criterion_refs: [ac-0001]
  - id: plan-todo-0002
    text: "Create the BJ-002 single-package Blood skeleton with a pinned toolchain, native entry, and offline build/test workflow."
    mandatory: true
    validation_hint: "Run blood check, blood test --show-output, blood test --engine native --show-output, and build the native entry from the package root."
    criterion_refs: [ac-0002, ac-0007]
  - id: plan-todo-0003
    text: "Add the BJ-003 typed Noul, Choice, and Score result model with fail-closed validation."
    mandatory: true
    validation_hint: "Run focused Blood tests for valid and invalid primitive boundaries, normalization, distribution completeness, labels, score levels, and non-finite numbers."
    criterion_refs: [ac-0003]
  - id: plan-todo-0004
    text: "Add BJ-004 offline schema 1 and schema 2 contract compilation with PyJev-compatible deterministic fingerprints and golden tests."
    mandatory: true
    validation_hint: "Run Blood parser/compiler tests for malformed TOML, unknown fields, Unicode, reordered keys, arrays, defaults, numeric edge cases, and exact upstream fingerprint fixtures."
    criterion_refs: [ac-0001, ac-0002]
  - id: plan-todo-0005
    text: "Add BJ-005 pure confidence and Noul-probability policies that reject missing or below-threshold results without exposing an actionable value."
    mandatory: true
    validation_hint: "Run blood test --show-output and inspect policy cases for below, equal, and above thresholds, missing confidence, incompatible types, and rejected-value privacy."
    criterion_refs: [ac-0003, ac-0004]
  - id: plan-todo-0006
    text: "Add BJ-006 explicit capability-checked fake-provider execution with deterministic call-count and failure tests."
    mandatory: true
    validation_hint: "Run end-to-end fake tests proving one call for a normal decision and zero calls for offline commands and capability failures, with no retries or provider substitution."
    criterion_refs: [ac-0003, ac-0005]
  - id: plan-todo-0007
    text: "Add BJ-007 offline validate/compile, provider-info, and fake-backed decide commands with documented machine output and exit mapping."
    mandatory: true
    validation_hint: "Run subprocess tests for valid and malformed contracts, paths with spaces, Unicode, stdin/file input, JSON stdout, stderr diagnostics, rejection exit 3, and fake-provider calls."
    criterion_refs: [ac-0004, ac-0005]
  - id: plan-todo-0008
    text: "Record the BJ-008 native HTTP/TLS readiness decision in @docs/compatibility.md from package/API security probes and mock-transport tests; keep transport unavailable if requirements cannot be met."
    mandatory: true
    validation_hint: "Run focused mock HTTP/TLS tests if supported, otherwise record the exact failing or unaudited capability, command output, and resulting live-provider status in @docs/compatibility.md."
    criterion_refs: [ac-0001, ac-0006]
  - id: plan-todo-0009
    text: "Add BJ-009 fixture-backed native TypeSafe execution, or record its unavailable status and the verified BJ-008 blocker."
    mandatory: true
    validation_hint: "Verify official protocol fields against fixtures, malformed-response behavior, credential redaction, no fallback/retry, and the advertised support status."
    criterion_refs: [ac-0006]
  - id: plan-todo-0010
    text: "Add BJ-010 fixture-backed native Liquid execution, or record its unavailable status and the verified BJ-008 blocker."
    mandatory: true
    validation_hint: "Verify the endpoint and request/response fixtures, explicit-model requirement, capability rejection, credential redaction, and the advertised support status."
    criterion_refs: [ac-0006]
  - id: plan-todo-0011
    text: "Publish BJ-011 MVP support documentation and full-check results, state remaining blockers, and defer work beyond BJ-011."
    mandatory: true
    validation_hint: "Run the full required Blood check/test/build commands from the package root and verify every README claim against implementation and recorded evidence."
    criterion_refs: [ac-0001, ac-0002, ac-0003, ac-0004, ac-0005, ac-0006, ac-0007]
---

# BloodJev MVP implementation plan

## Summary

This plan covers BJ-001 through BJ-011 only. BJ-001 begins with verification rather than architecture work. The current checkout is an initial skeleton with an Apache-2.0 license, a placeholder README, no Blood manifest or source, and an initialized but empty Taskledger namespace. The installed compiler is Blood 0.0.28, commit `de7e0ab5`, store vintage `b6a0044a`. A temporary package pinned to 0.0.28 compiled typed JSON, TOML parsing, algebraic data types, and SHA-256; its two tests passed under both VM and native engines, and its native executable exited 0.

The PyJev reference is tag `v0.2.1` at commit `905ba2cc8f370fc4b917fc258e84d770ce3826b1`, licensed Apache-2.0. Its source and tests have been inspected. The test suite could not be executed because this environment has no installed `pytest`. Official TypeSafe API documentation exposes a versioned System One OpenAPI contract. Liquid documentation identifies a hosted decision API, while the exact PyJev profile remains a narrower Noul/Choice/Score System One-compatible profile with an explicit model requirement.

The implementation will follow the compiler's generated package conventions and preserve the user-requested single repository. It will prioritize offline validation, compilation, typed results, policy, fake execution, and CLI. Native HTTP/TLS support is conditional on the actual Blood package APIs and security evidence. If TLS or another required capability cannot be verified, live adapters remain unavailable and the result is documented as an offline preview, not full PyJev parity.

## Implementation Changes

- BJ-001 records exact toolchain/upstream revisions, license and source audit, compiler probes, and the complete compatibility matrix in `docs/compatibility.md`.
- BJ-002 creates a pinned Blood package and native executable entry, using a single module tree and only dependencies shown to be needed by the verified implementation.
- BJ-003 through BJ-006 add typed primitive/result validation, offline contract compilation and fingerprint parity, pure policy behavior, and an explicit deterministic fake provider.
- BJ-007 adds the offline CLI surface and subprocess tests. Rejection keeps exit code 3 but does not return an actionable value.
- BJ-008 evaluates Blood HTTP/TLS capabilities before any live adapter claim. BJ-009 and BJ-010 use official protocol documentation and fixture-backed behavior, or remain unavailable with the blocker documented.
- BJ-011 documents build/test steps, actual outcomes, dependencies, licenses, privacy/security limits, platform support, and the implementation status. No work beyond BJ-011 is included.

## Tests

- Compiler capability probe already executed in `/tmp/bloodjev-capability-probe`: `blood check` passed; `blood test --show-output` passed 2/2; `blood test --engine native --show-output` passed 2/2; `blood build` produced a native executable which exited 0.
- Re-run `blood check`, `blood test --show-output`, `blood test --engine native --show-output`, and a native executable build after each relevant milestone and at BJ-011.
- Add focused unit and golden tests for primitive boundaries, malformed TOML/JSON, Unicode, canonical key ordering, array order, negative zero and numeric edge cases, fingerprints, policy boundaries, and invalid provider responses.
- Add fake-provider and CLI tests for exact call counts, zero-call offline/capability failures, no fallback or retry, output separation, path/stdin cases, and exit code 3 on rejection.
- Run mock HTTP/TLS tests only if the selected Blood packages support them. Otherwise preserve exact probe evidence and explicitly document why live providers are unavailable.
- Do not require credentials, network access, or a Python runtime for BloodJev's offline tests. The PyJev test suite was inspected but not run because `pytest` is unavailable in the environment.

## Assumptions

- The existing Apache-2.0 license is retained. Any copied/adapted upstream code or fixtures will preserve required attribution and NOTICE material.
- `.pyjev.toml` schema 1 and 2 semantics are the compatibility targets. Any deliberate divergence, including withholding actionable values after policy rejection, is versioned and documented.
- Fingerprints are deterministic identities, not signatures or proof of authenticity. Blood's available SHA-256 API is in an unaudited pre-alpha crypto namespace, so no security claim will be attached to its use.
- A live adapter is not required to be falsely marked supported. Documenting a transport/security blocker and completing the independent offline path is an accepted outcome under the supplied brief.
- Features after BJ-011 remain deferred until the MVP is reviewed.

## Out of Scope

- Evidence records, offline replay, evaluation/baselines, reevaluation, recipes, and bounded batch work from BJ-012 onward.
- Python, Rust, curl, or another foreign runtime as an end-user execution path or hidden fallback.
- Unverified provider protocols, model guessing, automatic provider switching, retries, or live tests that require secrets.
- Box/image parity, local inference, Windows support claims, publishing, releases, and external repository changes unless the verified MVP requirements establish them.
