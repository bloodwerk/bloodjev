# BJ-001 Compatibility Evidence

## Scope and status vocabulary

This record compares the inspected PyJev reference with the accepted BloodJev MVP plan. It was first prepared during BJ-001, before implementation. A status of `Target` remains planned work, not an implemented or tested feature.

- `Target`: required by the accepted plan, awaiting implementation and Blood tests.
- `Known difference`: an intentional difference called out in the accepted plan.
- `Implemented`: verified in Blood checks and tests; exact command evidence is in the implementation task record.
- `Deferred`: explicitly excluded from this MVP.
- `Open scope`: PyJev behavior is verified, but the accepted plan does not allocate implementation work or settle support.
- `Blocked`: no support claim until the named evidence exists.

## Exact pins

| Component | Pin | Evidence |
| --- | --- | --- |
| Blood compiler | `0.0.28`, commit `de7e0ab5`, store vintage `b6a0044a` | `blood --version` |
| PyJev reference | tag `v0.2.1`, commit `905ba2cc8f370fc4b917fc258e84d770ce3826b1` | `git -C /tmp/bloodjev-pyjev-reference tag --points-at HEAD` and `git rev-list -n 1 v0.2.1` |
| Probe package | package `bloodjev_capability_probe` version `0.1.0`, toolchain `0.0.28` | `/tmp/bloodjev-capability-probe/package.blood` |

The PyJev tag points to the checked-out commit. The PyJev checkout is a local reference at `/tmp/bloodjev-pyjev-reference`; it is not a BloodJev dependency.

## Blood capability probe

The temporary package at `/tmp/bloodjev-capability-probe` contains a typed `std.Json` round trip, TOML parsing through the Blood `toml` package, an algebraic data type, and SHA-256 over UTF-8 bytes. `package.blood` pins toolchain `0.0.28`; `lib.blood` contains the exercised code and two tests.

Commands rerun through Taskledger during this work:

```sh
blood --version
cd /tmp/bloodjev-capability-probe && blood check
cd /tmp/bloodjev-capability-probe && blood test --show-output
cd /tmp/bloodjev-capability-probe && blood test --engine native --show-output
cd /tmp/bloodjev-capability-probe && blood build -o /tmp/bloodjev-capability-probe/bloodjev-capability-probe
/tmp/bloodjev-capability-probe/bloodjev-capability-probe
```

Observed outcomes:

- `blood check`: passed.
- VM tests: 2 passed, 0 failed.
- Native tests: 2 passed, 0 failed.
- Native build: passed; produced the executable at the requested path.
- Native executable: exit status 0.
- Typed JSON preserved the non-ASCII string `réponse`; TOML returned schema `2`; the ADT compiled; SHA-256 of `abc` matched `ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad`.

These results demonstrate the small capabilities exercised by the probe. They do not establish JSON Schema support, production-safe crypto, HTTP/TLS behavior, certificate validation, transport testability, or complete PyJev semantics.

### HTTP/TLS probe findings

`blood pkg search http tls` found `http.tls` and described it as HTTPS support for `http` clients, marked `unaudited; not for production`. Dry-run dependency addition did not change files and required authority approval. The `http` package requested `.Clock`, `.Fs`, `.Net`, `.Process`, `.Random`, and `.Scheduler`; its transitive dependencies include `tls` and `tls.io`. A direct `tls` dry run requested `.Fs`.

Package availability and capability declarations do not verify certificate checking, hostname verification, timeout behavior, or a mock transport. Live adapters therefore remain blocked pending BJ-008 evidence.

## License and source audit

- BloodJev license: `/home/nahrstaedt/src/blood/bloodjev/LICENSE`, Apache License 2.0.
- PyJev license: `/tmp/bloodjev-pyjev-reference/LICENSE`, Apache License 2.0. `/tmp/bloodjev-pyjev-reference/pyproject.toml` declares `license = "Apache-2.0"`.
- PyJev source inspected: `pyjev/decisions.py`, `pyjev/compile.py`, `pyjev/identity.py`, `pyjev/pipeline.py`, `pyjev/policy.py`, `pyjev/results.py`, `pyjev/recording.py`, `pyjev/cli.py`, `pyjev/providers/base.py`, `pyjev/providers/capabilities.py`, `pyjev/providers/profiles.py`, `pyjev/providers/typesafe.py`, and `pyjev/providers/system_one.py`.
- Relevant tests inspected: `tests/test_compile.py`, `tests/test_decisions.py`, `tests/test_policy.py`, `tests/test_schema2_config.py`, `tests/test_recording_jsonl.py`, and `tests/test_v020_compatibility.py`.
- BJ-001 inspected PyJev source without copying code or fixtures. BJ-004 tests now include the legacy fingerprint fixture from `tests/test_v020_compatibility.py` at the pinned commit, with attribution in `src/contracts/parser.blood`; no implementation code was copied. Preserve the existing BloodJev license and re-evaluate NOTICE requirements before adapting upstream implementation.

The PyJev test command `python -m pytest -q` was attempted and could not run because this environment has no `pytest` module. This is not a passing upstream test result.

## BJ-004 implementation evidence

`src/contracts/parser.blood` parses and validates schema-1/2 contracts; `src/contracts/types.blood` holds typed contract values; `src/contracts/fingerprint.blood` computes deterministic decision fingerprints. Exact checks recorded in Taskledger:

- `blood check` (check-0095): passed.
- `blood test --show-output` (check-0096): 21 passed, 0 failed.
- `blood test --engine native --show-output` (check-0097): 21 passed, 0 failed.
- `blood build -o target/bloodjev` (check-0098): passed; `./target/bloodjev` (check-0099): exit 0.
- `blood lint` (check-0100): still fails only on four `unwired_export` warnings: the three BJ-003 result constructors and `compile_contract`. These public APIs are tested but await later execution/CLI wiring.

The upstream PyJev test suite remains unrun because `pytest` is unavailable in this environment.

## BJ-005 implementation evidence

`src/policy.blood` applies validated policy declarations to normalized judgments. Inclusive confidence and probability comparisons are pure; rejected outcomes contain only a stable reason. Taskledger checks:

- `blood check` (check-0107): passed.
- `blood test --show-output` (check-0108): 27 passed, 0 failed.
- `blood test --engine native --show-output` (check-0109): 27 passed, 0 failed.
- `blood lint` (check-0110): only five staged `unwired_export` warnings for the result constructors, `compile_contract`, and `apply_policy`; no other diagnostics.

## BJ-006 implementation evidence

`src/providers.blood` defines explicit fake-provider capabilities and deterministic responses; `src/engine.blood` checks primitive and size limits before execution and reports a per-execution call count. Tests cover Noul, Choice, and Score success, capability failures with zero calls, offline compilation with zero calls, provider failure without retry, and response-kind mismatch without substitution. Taskledger checks:

- `blood check` (check-0129): passed.
- `blood test --show-output` (check-0130): 33 passed, 0 failed.
- `blood test --engine native --show-output` (check-0131): 33 passed, 0 failed.
- `blood lint` (check-0132): only seven staged `unwired_export` warnings for result constructors and public compile, policy, fake-provider, and execution APIs; no other diagnostics.


## BJ-007 implementation evidence

`cli/main.blood` is now the native executable entry point. The offline command set is `validate FILE|-`, `compile FILE|-`, `provider-info`, and `decide FILE|- --provider fake --decision NAME`. File input is explicit; `-` reads stdin. There is no automatic `.pyjev.toml` search or `PYJEV_CONFIG` precedence. Commands emit JSON on stdout; diagnostics go to stderr. Exit codes are 0 for success, 1 for I/O or fake execution failures, 2 for usage, contract, and capability errors, and 3 for policy rejection. Rejection JSON contains a reason but no judgment value. Live providers remain unavailable.

The fake CLI constructs deterministic Noul, Choice, and Score results. Choice probabilities are uniform and the first canonical label is selected; Score probabilities are uniform. Compilation sorts named declarations so JSON output is invariant to TOML table order.

Taskledger evidence:

- `blood check` (check-0170): passed.
- VM tests (check-0172): 38 passed, 0 failed.
- Native tests (check-0171): 38 passed, 0 failed.
- `blood lint` (check-0173): 0 findings.
- Native build (check-0174): passed.
- Native CLI checks (check-0175): compile output was byte-identical across reordered decision tables; Choice and Score fake decisions succeeded with one call each.
- Native CLI integration (check-0176): explicit Unicode/space-containing path, stdin, malformed-contract stderr/exit mapping, and policy rejection exit 3 with no result value. Provider info reports fake-only capabilities.

## BJ-008 native HTTP/TLS readiness

**Decision: not ready for live providers.** No HTTP/TLS dependency was added and no provider is advertised as live. The focused package and API probes do not establish production-safe transport or a mockable HTTP client.

Evidence collected through Taskledger:

- `blood pkg search http tls` (check-0177) labels `http.tls` “unaudited; not for production.” Its declared capabilities include `Clock`, `Fs`, `Net`, `Process`, `Random`, and `Scheduler`.
- `blood pkg search tls` (check-0179) labels both `tls` and `tls.io` “unaudited; not for production.” The catalog describes TLS 1.3 and certificate checks, but that is not an audit result.
- `blood pkg add http.tls --dry-run` (check-0178) made no file changes and required authority approval. It listed transitive `http`, `tls`, and `tls.io` dependencies and broad process, network, filesystem, clock, random, and scheduler capabilities. `blood pkg add tls.io --dry-run` (check-0180) also required authority approval and made no file changes.
- `blood pkg search mock transport` (check-0183) found no first-party mock-transport package.
- `blood map --sig 'std.sys.Net*' 'std.http*' 'std.net*'` (check-0185) found only raw `std.sys.Net` descriptor operations, not an HTTP request client or injectable transport. The standard library does provide `std.sys.TlsRoots.Test` for in-memory trust-root fixtures (check-0181/0182); this does not mock HTTP or prove TLS peer/hostname validation.

No focused HTTP/TLS integration test was run because the catalog marks the available TLS packages unaudited and the probe found no mock HTTP transport. Certificate-chain and hostname validation, SNI, redirects, timeouts, cancellation, response behavior, and injectable transport security remain unverified. BJ-009 and BJ-010 must therefore record live TypeSafe and Liquid as unavailable, with the fake provider as the only executable provider.

## BJ-009 TypeSafe provider status

**Unavailable.** No native TypeSafe adapter, credential lookup, or network request path was added. The native `provider-info` command exposes only `fake` (check-0176), and `decide` requires `--provider fake`. The BJ-008 package/API evidence shows the available HTTP/TLS path is unaudited and lacks a verified mock transport (checks 0177, 0178, 0183, and 0185). Consequently, fixture-backed protocol behavior, malformed-response handling, credential redaction, and secure transport behavior are not established. No TypeSafe credentials were read and no live request was made. TypeSafe remains blocked; the fake provider is the only supported execution path.

## BJ-010 Liquid provider status

**Unavailable.** BloodJev has no Liquid or System One adapter, credential lookup, or network request path. The PyJev reference documents the Liquid endpoint `https://api.liquid.ai/decisions` and an explicit-model requirement, but no BloodJev request/response fixtures or native transport tests exist. The BJ-008 evidence blocks the same unaudited HTTP/TLS dependency and mock-transport gap. The advertised CLI remains fake-only (check-0176); no `LIQUID_API_KEY` was read and no live request was made. Endpoint behavior, model enforcement, capability handling over the wire, and credential redaction are not claimed as supported.
## Compatibility matrix

The baseline column records inspected PyJev `v0.2.1` behavior. BloodJev statuses record verified implementation evidence and staged gaps under the accepted MVP plan.

| Surface | PyJev v0.2.1 baseline | BloodJev MVP status |
| --- | --- | --- |
| Config file and schema selection | TOML `.pyjev.toml`; explicit path takes precedence, then `PYJEV_CONFIG`, then nearest parent search. Missing schema means schema 1. Only integer schemas 1 and 2 are accepted. | `Implemented (BJ-004/BJ-007)`: schema 1/2 parsing and validation are offline; CLI accepts an explicit file or `-` for stdin. Automatic `.pyjev.toml` discovery, `PYJEV_CONFIG`, and parent search are not implemented. |
| CLI commands and output | PyJev exposes configuration, decision, provider, and evaluation workflows beyond this MVP subset. | `Implemented (BJ-007 subset)`: `validate`, `compile`, `provider-info`, and explicit fake `decide`; successful and rejected decision output is JSON on stdout, diagnostics are on stderr. No live provider command is exposed. |
| Schema 1 | TypeSafe-default legacy contract. Schema 1 decision fields are `type`, `question`, primitive-specific fields, and optional `model`; schema-2 provider, policy, and state fields are rejected on decisions. | `Implemented (BJ-004)`: absent schema defaults to 1; Noul, Choice, and Score contracts are parsed and validated. Unknown root and metadata fields are rejected more strictly than PyJev. |
| Schema 2 | Supports `default_provider`, provider tables, decision provider/model/policy bindings, `state_schema`, `state_include`, and named policies. Schema 2 rejects unknown root, metadata, provider, policy, and decision fields. | `Implemented (BJ-004 parser)`: validates provider declarations, references, bindings, named policies, and unknown fields without credentials or network. `state_schema` and `state_include` are explicitly rejected as unsupported; policy evaluation remains BJ-005. |
| Noul contract | `question`, optional `true` and `false` criteria, optional model. Content is a nonempty string, object, array, or `None`; non-JSON values and non-finite numbers are rejected. | `Implemented (BJ-004)`: typed Noul contract parsing, optional question/criteria, and recursive JSON-compatible nested content validation. |
| Choice contract | Options are a TOML table with 2 through 255 nonempty labels. Descriptions are JSON-compatible content or `None`. | `Implemented (BJ-004)`: validates option count and labels, preserves descriptions, and canonicalizes option-map order for fingerprints. |
| Score contract | Ordered `levels` array with 2 through 10 JSON-compatible entries. Array order is semantic. | `Implemented (BJ-004)`: validates 2 through 10 levels and preserves their array order in fingerprints. |
| Bundle contract | A bundle has a nonempty `questions` table of primitive decisions; children cannot set their own model. PyJev also supports bundle results and provider calls. | `Open scope`: not allocated in the accepted plan; contract parsing explicitly rejects bundles as unsupported. |
| Box contract | Box is an upstream primitive and is experimental on the TypeSafe profile; it needs image-capable execution. | `Deferred`: excluded by the accepted plan; contract parsing explicitly rejects Box as unsupported. |
| State validation/projection | Schema 2 can use an inline or external JSON Schema and `state_include` paths. External schema paths are resolved relative to the config. | `Open scope`: source semantics are verified, but no accepted milestone covers JSON Schema. Schema-2 contracts using `state_schema` or `state_include` are rejected. |
| Decision fingerprint | `decision_spec_fingerprint` hashes compact, sorted-key, UTF-8 JSON for `{schema, decision}` using SHA-256. Object key order is canonicalized, array order is preserved, and optional `model` is in the decision declaration. Runtime state and config location are excluded. | `Implemented (BJ-004)`: exact upstream golden plus Unicode, nested-object sorting, array-order, binding-exclusion, signed-zero, exponent-boundary, and int64 tests pass. Canonical floats match Python spelling. No security/signature claim. |
| Contract and binding identities | PyJev separately hashes semantic contract content (including optional state schema/projection, excluding provider/model/policy), execution binding (provider, adapter, model, base URL), and policy. | `Target` only where required by the accepted plan; do not conflate these identities with the decision fingerprint. |
| Noul result | Typed result carries probability-of-true as `value`, model, usage, raw response, and optional request/provider metadata. | `Implemented (BJ-003/BJ-006/BJ-007)`: validated typed result is exercised by the one-shot fake engine and serialized by the CLI. The MVP returns a deterministic local fake value and does not provide live-provider metadata. |
| Choice result | Carries selected string label, confidence, probability map, model, usage, and metadata. | `Implemented (BJ-003/BJ-006/BJ-007)`: validated typed result is exercised by fake execution and serialized by the CLI; the fake uses uniform probabilities and selects the first canonical label. Live model and usage metadata are not provided. |
| Score result | Carries fractional score, confidence, integer-keyed probability map, legend, model, usage, and metadata. | `Implemented (BJ-003/BJ-006/BJ-007)`: validated typed result is exercised by fake execution and serialized by the CLI; the fake uses a uniform distribution and preserves the contract legend. Live model and usage metadata are not provided. |
| Provider-result validation | TypeSafe copies SDK response fields into result dataclasses; PyJev's result dataclasses do not independently validate distributions, selected-label membership, or numeric ranges. | `Implemented (BJ-003/BJ-006/BJ-007)`: typed Noul, Choice, and Score constructors reject invalid ranges, distributions, labels/indexes, and score consistency. All three are used by deterministic fake execution and the CLI. |
| Named policy declarations | Schema 2 only: confidence `minimum`, or probability with exactly one of `at_least`/`at_most`. Thresholds must be finite numbers in `[0,1]`; booleans are not numbers for this check. | `Implemented (BJ-004 parse/validation)`: confidence and probability declarations, finite range checks, and exactly-one probability bound are validated. Runtime comparison is implemented in BJ-005. |
| Policy comparisons | Confidence gates apply to Choice/Score (and upstream Box) and accept `confidence >= minimum`; missing confidence rejects. Noul probability gates accept `value >= at_least` or `value <= at_most`. Both comparisons are inclusive. | `Implemented (BJ-005)`: pure inclusive gates for Choice/Score confidence and Noul probability; missing confidence is rejected. Current Choice/Score types require confidence, Box is deferred, and incompatible policy/result pairs return an error. |
| Rejected policy result | PyJev's `Rejected` object contains the full result, so callers can inspect its actionable value. CLI named-policy rejection emits only a rejection summary; `--value`/`--pluck` are refused. | `Implemented (BJ-005/BJ-007 privacy)`: rejection outcomes contain only a stable reason. CLI returns exit 3 and emits a JSON rejection summary without the judgment or observed value. |
| TypeSafe provider | Built-in `typesafe` uses the official `typesafe-sdk`, `TYPESAFE_API_KEY`, and the SDK's default model resolution. PyJev advertises Noul/Choice/Score/Box, bundles, assets/images, model listing, 255 Choice options, and 10 Score levels. | `Blocked`: do not advertise live support until Blood HTTP/TLS security, documented request/response behavior, protocol fixtures, and security behavior are verified. |
| Liquid provider | Built-in `liquid` uses `system-one-sdk` through the TypeSafe SDK transport at `https://api.liquid.ai/decisions`, requires `LIQUID_API_KEY` and an explicit model, and advertises Noul/Choice/Score, bundles, structured entries, 255 options, and 10 levels. It does not advertise Box, images/assets, or model listing. | `Blocked`: same BJ-008 transport gate. No foreign-runtime fallback or protocol claim. |
| Provider selection/fallback | Profile selection is explicit; capability checks happen before a request. PyJev documents no automatic provider switching after failure. | `Implemented (BJ-006/BJ-007 fake only)`: CLI requires explicit `--provider fake`; primitive and size limits are checked before the one-shot call. There is no retry or provider substitution. Live profiles remain unavailable pending BJ-008. |
| Record schema/privacy | JSONL record format `pyjev-decision-record`, schema version 1. Required fields: `format`, `schema_version`, `record_id`, `timestamp`, `decision`, `execution`, `result`, `usage`, `request_id`; optional `state` and `raw_response`. Default serialization omits state and raw response. Parser rejects unknown/missing fields, duplicate JSON keys, malformed lines, and unsupported schema. | `Open scope`: the upstream baseline is recorded, but the accepted BJ-001 through BJ-011 plan has no explicit record implementation todo or acceptance criterion. |
| Error behavior | Config/compile validation is local. Provider capability errors occur before requests. The CLI maps runtime, credential, API, network, and I/O failures to exit 1; usage/local validation errors to 2; policy rejection to 3; and evaluation-quality assertions to 4. | `Implemented (BJ-007 subset)`: usage, contract, and capability errors exit 2; I/O and fake execution errors exit 1; policy rejection exits 3. Errors emit diagnostics on stderr without success JSON on stdout. Evaluation-quality exit 4 and live-provider error mappings are outside this MVP. |
| Upstream test evidence | Relevant tests cover schema, compilation, policy boundaries, JSONL privacy/errors, and release compatibility. The tests were inspected but not executed here. | `Blocked on environment`: `pytest` is unavailable; this record must not be treated as an upstream passing test run. |

## External protocol references

The inspected PyJev provider documentation points to the official TypeSafe documentation at `https://docs.typesafe.ai/` and its structured-content documentation at `https://docs.typesafe.ai/primitives/advanced`. The TypeSafe API documentation and Liquid decision API documentation were inspected during planning. This documents the reference used; it does not establish that Blood can safely implement either transport.

## BJ-011 final verification

The support scope, platform limit, and runtime boundary are published in `README.md`. Final package-root evidence:

- `blood check` (check-0192): passed.
- VM tests (check-0193): 38 passed, 0 failed.
- Native tests (check-0194): 38 passed, 0 failed.
- `blood lint` (check-0195): 0 findings.
- Native build (check-0196): passed; the check-0197 native CLI integration also confirmed fake-only provider info.
- Native CLI subprocess coverage (check-0197): deterministic compile ordering, Choice and Score execution, fake-only provider info, explicit Unicode and space-containing paths, stdin, malformed-contract stderr/exit handling, and privacy-preserving policy rejection.

Remaining blockers and deferred scope are explicit: live TypeSafe and Liquid remain unavailable because HTTP/TLS is unaudited and a mock transport is missing; the upstream PyJev tests remain unrun because `pytest` is unavailable; automatic config discovery, bundles, Box, state-schema validation, JSONL recording, and evaluation-quality exit code 4 are outside this MVP. Work beyond BJ-011 is deferred.

## MVP outcome

BloodJev delivers the accepted offline-first subset with native Blood code, deterministic fingerprints, typed results, policy gates, fake execution, and a JSON CLI. Compatibility gaps remain visible and are not represented as full PyJev parity. TypeSafe and Liquid are explicitly unavailable, and work beyond the BJ-011 boundary is deferred.

## 0.2.0 current results (BJ-012..BJ-029, 2026-12-30)

Historical MVP evidence above is unchanged. The 0.2.0 milestone adds the System One codec, Box and bundles, typed state, recording/replay, an additive CLI and eight native demos, all verified on Linux x86_64 with Blood 0.0.28 (Taskledger run-0002):

- `blood check`: passed.
- VM tests: 130 passed, 0 failed, 0 skipped.
- Native tests: 130 passed, 0 failed.
- `blood lint`: 0 findings.
- Native build: passed; CLI subprocess coverage confirmed fixture decide output, blocked live provider with zero network calls, replay identity verification and demo dispatch (checks check-0001..check-0026).
- Upstream fingerprint goldens for schema 1/2, Box and Bundle match pinned PyJev v0.2.1 semantics.

Compatibility notes for 0.2.0:

- One assertion inside the 0.1.0 test `contract validation rejects unknown fields, unsupported state, and primitives` was updated: box and bundle contracts are now implemented (BJ-015), so the test asserts a different invalid shape. All other assertions of that test and all 0.1.0 fingerprint fixtures are byte-identical. A second assertion (`state_schema = true`) moved from rejected to accepted when BJ-016 implemented pinned PyJev state semantics; it now asserts `state_schema = 5` is rejected instead.
- `decide --provider fake` output shapes and exit codes are unchanged.
- Live TypeSafe remains unavailable (security gate, docs/security-model.md); Liquid parity remains deferred. Upstream PyJev pytest suites remain unrun (pytest unavailable), so PyJev behavioral parity is claimed only against the pinned fixtures and goldens cited above.


## 0.3.0 current results (BJ3-001..BJ3-013)

Final verification (`taskledger` checks check-0197..check-0201):

- `blood check`: passed.
- VM tests: 240 passed, 0 failed. Native tests: 240 passed, 0 failed.
- `blood lint`: 0 findings outside the vendored upstream trees.
- Native build: passed; every README quickstart command was executed against
  the built binary before publication of this document.

0.3.0 compatibility notes:

- All 0.2.0 fingerprint fixtures and golden hashes are unchanged; schema 1/2,
  Box and Bundle semantics remain pinned to PyJev v0.2.1.
- Legacy `decide --provider fake`, `replay`, `demo NAME --case CASE` output
  shapes and exit codes are unchanged (byte-compatible).
- The live transport is implemented behind the BJ-017 gate and remains
  gate-blocked; no live behavior is verified or claimed (see
  [docs/security-model.md](security-model.md)).
- Registry publication is blocked (no publish command in the pinned
  toolchain); verified local consumption is documented in
  [docs/package-installation.md](package-installation.md).
- Platform support: Linux x86_64/glibc only. macOS, Windows, musl and other
  architectures are untested. The vendored `tls.awslc` ships pinned prebuilt
  archives for several targets; only linux-x64 is exercised here.
- Upstream PyJev pytest suites remain unrun (pytest unavailable); parity is
  claimed only against the pinned fixtures and goldens cited above.
