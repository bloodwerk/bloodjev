# Testing and CI

Deterministic, credential-free verification for BloodJev (BJ3-012). All
commands below were run and their exact outputs recorded here; no claim is
based on an unrun command. Platform: Linux x86_64 with glibc (the only tested
platform; other platforms are unsupported by claim).

## Default CI lanes (`.github/workflows/ci.yml`)

Job permissions are `contents: read` for every job; the workflow references no
secret, writes nothing to the repository and uploads no artifact. No
production key exists in PR jobs, forks or artifacts by construction. There
is no live job; a live smoke job would be manual, protected, explicitly
approved and bounded (docs/security-model.md), and live APIs are never an
ordinary test dependency.

| Job | Command | Purpose |
|---|---|---|
| `verify` | `blood check` | typecheck and ownership |
| `verify` | `blood test --show-output` | unit, conformance, integration, regression (VM lane) |
| `verify` | `blood test --engine native --show-output` | same suite on the native engine |
| `verify` | `blood lint` | soundness and style (vendored trees excluded from expectations) |
| `verify` | `blood build bloodjev_cli.main -o target/bloodjev` | native build |
| `verify` | `./target/bloodjev demo ... --provider fixture` | offline showcase smoke |
| `consumer` | `blood pkg lock && blood check && blood build` plus a run from `/tmp` | external consumer integration (facade import, offline decision, unrelated cwd) |
| `security` | `blood test -k matrix -k canary -k secret -k permission -k preflight -k cancel -k redact -k symlink -k escape` | isolated security, TLS and adversarial suites |
| `hygiene` | `./scripts/secret-scan.sh` | deterministic secret scanning |
| `hygiene` | `./scripts/inspect-dist.sh` | release artifact content inspection |

The toolchain (Blood 0.0.30) is installed from a checksum-verified download
and pinned in `package.blood`, `package.lock` and `workspace.blood`. CI makes
no network calls beyond toolchain installation and dependency fetch. No job
receives API keys; the security lane runs locally only and live checks
self-skip without `BLOODJEV_API_KEY`.

## Test layers and current counts

Latest full run on Blood 0.0.30 (Linux x86_64): `blood test --show-output` =
247/247 passed, `blood test --engine native --show-output` = 247/247 passed,
`blood lint` exit 0 (vendored advice only), `blood check` ok, `blood build` ok,
`showcase` zero provider calls. No live tests ran; live checks self-skip
without a credential. Skips are reported separately and are not passes.

| Layer | Where | Coverage highlights |
|---|---|---|
| Unit | `src/**` | config precedence, secret abstraction (redacted `Secret`, rotation, logout), endpoint validation (`TransportEndpoint.new`), primitive builders and boundaries, typed errors, redaction |
| Conformance | `src/protocol/**`, `src/contracts/**` | pinned OpenAPI decode (`docs/spec/typesafe-openapi.json`), PyJev fingerprint parity (`schema one matches the upstream historical fingerprint`, `Python float exponent boundaries match canonical fingerprint bytes`), model decode, mixed bundles, malformed wire data |
| Integration | `cli/tests.blood`, `apps/**`, `src/client.blood` | CLI exit codes 0/1/2/3, fixture path discovery, profile lifecycle, injected scripted transport, external consumer (CI `consumer` job), showcase demos |
| Security | `src/transport/https_tests.blood`, `src/auth/**`, `src/evidence/**`, `src/config/**`, `cli/playground.blood` | full local TLS matrix (valid chain, wrong host, bounds, cancellation), no-echo secret input and no argv secrets, permission failures, symlink and path attacks, canary leakage (nested state, headers, errors, traces, exports), zero-call preflight |
| Live | none | blocked behind the BJ-017 security gate; the optional manual live job is not configured and no live result is claimed |
| Regression | whole suite | golden fingerprints, the eight showcase cases with fixture provenance, legacy API and CLI compatibility |

Adversarial additions from section 13, all present in the suite: empty and
oversized inputs (`CLI refuses empty input values before any work`,
`oversized bodies deep values and question counts are rejected`), malformed
UTF-8 (`CLI rejects malformed UTF-8 input files with a typed error`), duplicate
names (`score rejects duplicate indexes`, `policy rejects invalid thresholds`,
duplicate CLI flags and choices), invalid probability distributions
(`normalization fails closed on malformed distributions`), wrong-kind, missing
and extra results (`missing extra and wrong-kind results fail closed`), atomic
rejection (`mixed bundle evaluates through one request with atomic policy
rejection`), image size and unsupported media (`oversized images are rejected
before use`, the BloodVision `unsupported-media` case), interrupted writes
(`truncated and corrupt record lines are rejected with typed errors`),
permission failures (`permission failures map to a typed profile error`),
cancellation (playground and the TLS matrix), and repeated login/logout
(`CLI auth supports repeated login and logout cycles without leaking state`).

## Security suite

`blood test --show-output` with `-k matrix -k canary -k secret -k permission
-k preflight -k cancel -k redact -k symlink -k escape` selects 37 tests
(latest run: 37/37 passed), isolated in the `security` job. The TLS matrix
runs only against local test servers and the gated live adapter; no test
contacts an external service.

## Secret scanning (`scripts/secret-scan.sh`)

Deterministic scan of every tracked file for credential-shaped material (PEM
keys, bearer tokens, provider key shapes, key and secret assignments). The
only exemptions are a reviewed baseline of synthetic markers whose purpose is
to test exclusion and redaction rules:

- `tests/fixtures/demos/bloodaudit/sample-problem/secrets.env|this-must-be-excluded`
- `src/transport/https_tests.blood|matrix-canary-secret`

Latest run: `3 pattern hit(s) across tracked files; baseline entries: 2`,
exit 0. The scanner was negative-tested by planting a `ghp_` token: it failed
the run and listed the file, and passed again after removal.

## Release artifact inspection (`scripts/inspect-dist.sh`)

Builds `git archive HEAD` and asserts that no `.env*`, `credentials.toml`,
`config.local.toml`, `.bloodjev/`, `recordings/`, `artifacts/`, `target/`,
`coverage/` or key-material file is present. Latest run: `410 archive
entries; 209 under tests/fixtures/` (test and demo assets), exit 0.

## Policy

Tests are never removed to achieve green CI. Failures are reported with the
exact command, test name and count. Unsupported platforms are named as
unsupported, not assumed.
