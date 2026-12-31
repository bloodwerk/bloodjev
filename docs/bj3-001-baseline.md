# BJ3-001 baseline and feasibility report

Date: 2026-12-31. Repository HEAD: `5aa121141f913719254238edb0c592ef90122f5d806bba5a1571f372c9413df4` on `main`. The implementation brief was an untracked user-provided file at baseline; it and its Windows Zone.Identifier are left untouched. No other tracked or untracked project changes were present before this report.

## Toolchain and reproducible baseline

- Blood 0.0.28, build `#de7e0ab5`, store vintage `#b6a0044a`.
- Linux WSL2 x86_64, kernel `6.18.33.2-microsoft-standard-WSL2`; clang 21.1.8.
- `package.blood`: BloodJev 0.1.0, toolchain 0.0.28, entry `bloodjev.main`, direct `toml` dependency.
- `package.lock`: `toml` 0.1.0 at `c3b7430d145e`, BLAKE3 `8b3f303c8b4fbc3ea24e8b92f94b2920a6966a402181104258ab8a4759dbf10f`.
- `blood check`: passed, Taskledger `check-0001`.
- `blood test --show-output`: 130/130 passed, `check-0002`.
- `blood test --engine native`: 130/130 passed, `check-0003`.
- `blood lint`: 0 findings, `check-0004`.
- `blood build bloodjev.main -o target/bloodjev`: passed, `check-0005`.
- Catalog probes: `blood pkg search tls` and `http` passed, `check-0006` and `check-0007`; keyring/secret/credential/curl search returned no first-party matches, `check-0010`.
- `blood pkg info` without a name returned usage exit 2 (`check-0008`); corrected `blood pkg info toml` passed (`check-0009`). This is a malformed probe, not a baseline code failure.
- Catalog evidence: `tls` and `tls.io` say unaudited/not for production; `http.tls` also says unaudited/not for production; `tls.awslc` is early and requires FFI. Dry runs showed transitive capability grants and FFI approval are required. No package was added.

The five implementation baseline commands above pass on this host. These observations establish no other platform support.

## Repository and compatibility inventory

Exact source-path inventory: Taskledger `check-0014` (`git ls-files '*.blood'`). The checkout contains 23 Blood files, including 21 implementation modules and two manifests/library entry files. Source public declarations were recorded in `check-0012` (180 `pub` declaration lines). Existing package namespace is `bloodjev`. Existing structure and responsibilities are described in `docs/architecture.md`; API entry points and supported CLI are in `lib.blood` and `docs/api-cli.md`.

Compatibility and command inventory:

| Surface | Baseline behavior and preservation target |
|---|---|
| Contracts | TOML schema 1 and 2, strict validation, PyJev-compatible deterministic fingerprints, provider/model/policy bindings kept outside the decision fingerprint. |
| Wire protocol | System One Noul, Choice, Score, Box and mixed bundles; canonical encoding and identities; typed error decoding; models decode. Preserve names, ordering, numeric formatting and stable errors. |
| Results and policy | Typed bounded probabilities, confidence, normalized distributions and boxes; inclusive policy bounds; rejection omits actionable judgment values; atomic named bundle results. |
| Execution | Fake and fixture paths offline; fixture matches exact request identity; one request for a bundle; capability and state rejection before send; no retries or fallback. |
| Evidence | Version-1 JSONL identity and exact offline replay; policy reevaluation is separate and linked. Do not alter compatibility semantics or imply hashes are signatures. |
| CLI | `validate FILE|-`, `compile FILE|-`, `provider-info`, `decide FILE|- --provider fake|fixture|typesafe --decision NAME [--state FILE] [--model ID] [--fixtures DIR]`, `replay RECORD --contract FILE`, and `demo NAME --case CASE --provider fixture [--fixtures DIR]`. Exact docs and behavior are in `docs/api-cli.md`; current usage is in `cli.blood`. Preserve exit codes 0 success, 1 I/O/execution, 2 usage/contract/capability/identity, 3 policy rejection. |
| Fixtures | `check-0015` records all 132 tracked paths. Eight provenance manifests distinguish seven demo fixture families plus official and synthetic System One material. Aggregate baseline over sorted `sha256sum` output: `10c6c26297bc30bb99b69ef6432505c6a8ccb3177b0f956a18e0008e0cc0ec22`. Preserve bytes, provenance labels and path resolution. |
| Test names | `check-0013` records existing in-source test declarations; the actual baseline is 130 tests executed and passing on both engines. |

Golden values asserted in `contracts.blood` and to retain byte-for-byte:

| Case | Expected fingerprint |
|---|---|
| Schema 1 PyJev historical Noul | `ddaadcb3a1a09005b371c253d664bdb99e4b6a4a989009d77af438e2e65a7626` |
| Schema 2 Choice | `8d612f8ea516aef2237a6a514ee9de45bc9c8dfebfc0e31a015e7c7b8e57220f` |
| Canonical nested object / Unicode / float | `da7e13137a883665fd16ce54ce2815a0809a417341e786e74f1267226c3c1787` |
| Python float exponent boundaries | `3666ff4633798bbe2e55d43080844ab3fd32e57b5a8b1fae91a89c6896be3a54` |
| Box | `011f2eb46004e6f0ba689599cd5e26479f7a072e9d84f6133f480d903978c7b5` |
| Mixed bundle | `90732e3eb7a96391e2c652905e2c3b7d7a4a6cd9784987b55c808d8cdd6498d6` |
| System One fixture specification digest | `9effe21f1d0faf71176670bed554232678652a0332784f136649619dc989d917` |

Stable policy rejection codes are `probability_below_minimum`, `confidence_below_minimum`, `missing_confidence`, `probability_above_maximum`; atomic bundle rejection is `atomic_policy_rejection`. Wire/API categories include `http_400`, `http_422`, `http_status`, authentication (401/403), rate limit (429), server (5xx), client request (other 4xx), malformed wire data, and typed transport failures. CLI error codes for evaluation are recorded by `evaluation_error_code` in `recording.blood`. Do not collapse these into success or expose rejected values.

## Layout and external package probes

A disposable package at `/tmp/bloodjev-layout-probe` used a nested `nested/answer.blood` with namespace `layoutprobe.nested`. `blood check` passed, `blood build layoutprobe.main -o bin/probe` passed, the executable returned 0, and a one-test nested module suite passed (1/1). This verifies recursive nested source discovery and namespace qualification for the pinned compiler. A first test invocation before adding a test was refused with zero matching tests; it was corrected by adding an inline probe test. No repository files were changed by this probe.

A separate consumer used supported Git dependency syntax to fetch `github:bloodwerk/bloodjev` branch `main`, resolving to the baseline commit and package version 0.1.0. Consumer `blood check` fails: the binary package has no capability contract for external use, its numerous CLI/showcase definitions require Fs/Stdio/Process, and imported-package checks reject many tests that call `provide { std.sys.SystemFs }` because fetched packages cannot install that host service. Adding Fs/Process/Stdio to the consumer's direct dependency did not resolve the SystemFs failures. This is a verified packaging blocker, not evidence that an external SDK consumer works. Move executable CLI/apps and host-wired tests behind project-owned package boundaries, expose a separately consumable pure SDK package, then rerun the consumer from outside the repository. The attempted `blood pkg add ...@main` form looked for a tag and failed; supported `--branch main` worked.

## API compatibility and transport ADR

Reviewed checked-in `docs/spec/typesafe-openapi.json` (OpenAPI 3.1, TypeSafe 0.2.0), existing conformance documentation and the live `https://docs.typesafe.ai/api/system-one` page on 2026-12-31. Both specifications describe the fixed origin `https://api.typesafe.ai`, `GET /v1/models`, `POST /v1/systemone`, and `Authorization: Bearer <API_KEY>`. Operation-level OpenAPI security requires HTTPBearer even though the document's top-level `security` is empty; do not infer unauthenticated access from the top-level value. `/v1/models` returns `models` entries with name, description and release_date. System One JSON requests contain state, named questions and optional model/assets; body and query model must agree. Responses contain model, named typed answers and token usage. The documented danger-zone headers are `TypeSafe-Danger-Zone-Images: true` and `TypeSafe-Danger-Zone-Long-Context: true`. 400 and 422 schemas are documented; the current OpenAPI does not define 401/403/429/5xx response schemas. Existing request/response semantics are detailed in `docs/system-one-conformance.md`. No live request or model availability was verified.

Transport decision: **remain fail-closed; backend not selected or approved.**

| Option | Evidence | ADR disposition |
|---|---|---|
| Native Blood TLS | Catalog offers `tls` / `tls.io`, explicitly unaudited and not for production. | Cannot satisfy BJ-017 now. |
| AWS-LC Blood TLS | Catalog describes `tls.awslc` as early; dry run requires FFI and transitive privileges. | Not approved; ABI, distribution, callback and lifecycle review is outstanding. |
| libcurl FFI | Blood 0.0.28 supports C source/archive linkage and native FFI. Host has libcurl 8.23.0, but that is not a distributable dependency, trust-store policy, callback proof, supported-platform matrix or security review. No C shim or package was added. | Candidate for investigation only. Requires separate explicit maintainer approval before any shim or activation. Do not run curl subprocesses in production. |

Linux Secret Service binaries (`secret-tool`, `gnome-keyring-daemon`) are present locally, but no first-party Blood keyring package was found. Their availability does not prove a safe Blood IPC integration, desktop-session behavior, or cross-platform store support. Do not use shell commands as a secret transport; protected-file fallback and keyring selection remain unresolved pending API and platform review.

## Dependency direction and decisions

Target layering: pure protocol/DTO/encoding and contract parsing/fingerprints → state/results/policy → engine and transport interface → fixture and approved HTTPS providers → client facade → CLI/apps. Evidence depends on stable typed semantics and remains offline by default. CLI and apps must not duplicate codecs or become core dependencies.

Open decisions: supported OS keyring integration; explicit protected-file fallback details; approved TLS backend or shim; service error body and rate-limit mapping beyond the published schemas; multipart image support; current model/capability metadata; package/version release and publication. Package registry is not centralized: Blood 0.0.28 documents Git tags and pinned Git dependencies as its supported distribution path. The current manifest `0.1.0` differs from 0.2.0 documentation; set 0.3.0 only at release.

## Security gate and next actions

`docs/security-model.md` records BJ-017 as NOT PASSED and tracks task-0003 (`typesafe-live-security`). Task-0003 is still draft, with no approval evidence. Approval of task-0004's implementation plan did not authorize a native FFI exception, live adapter activation, live spend or publication. Keep the TypeSafe adapter blocked. Continue independent offline restructuring and API work; return to task-0003 for the reviewed transport ADR, approval and TLS evidence before any activation.
