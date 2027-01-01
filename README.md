# BloodJev

BloodJev is a native Blood decision library and CLI. It compiles typed TOML
decision contracts offline, computes deterministic fingerprints, executes
deterministically through a fixture provider or a fake provider, applies
caller-owned policy, and records replayable evidence. Probabilistic
intelligence, deterministic execution: model output is untrusted data, never
authority.

- Contracts: PyJev-compatible schema 1/2 TOML with Noul, Choice, Score, Box and
  mixed named bundles. Fingerprints match pinned PyJev v0.2.1.
- Execution: one request per evaluation, typed results, fail-closed decoding,
  explicit provider selection. No retries, no fallback, no foreign runtime.
- Policy: inclusive confidence/probability policies with atomic bundle
  disposition. Rejections carry stable reason codes, never actionable values.
- Evidence: versioned JSONL records with deterministic ids, offline replay and
  separately authorized policy reevaluation.
- Showcase: eight executable native demos behind one command (see
  [docs/showcase.md](docs/showcase.md)).

## Support matrix

| Capability | Status | Evidence |
|---|---|---|
| Contract compile/validate/fingerprints (Noul/Choice/Score/Box/Bundle) | verified | `blood test`, upstream goldens in `src/contracts/parser.blood` and `src/contracts/fingerprint.blood` |
| System One codec (POST /v1/systemone, GET /v1/models) | verified offline | [docs/system-one-conformance.md](docs/system-one-conformance.md), `src/protocol/system_one/` tests |
| Fixture provider (provenance-labeled, identity-matched) | verified | `src/fixture_provider.blood` tests |
| Fake provider (legacy deterministic) | verified, unchanged | `src/providers.blood`, `src/engine.blood` tests |
| Typed state validation and projection | verified | `src/state/{projection,schema_io,types,validation}.blood` |
| Recording and offline replay | verified | `src/evidence/{record,replay,storage,tests,types}.blood` |
| Live TypeSafe HTTPS | **blocked** | [docs/security-model.md](docs/security-model.md); zero network calls by construction |
| Liquid provider parity | not in scope | follow-up only |

The fixture provider runs the real codec, normalization and policy path against
provenance-labeled local files. Fixture values are **synthetic authored data**,
never model output, and every report says so. Live support would require the
security gate in `docs/security-model.md` plus separate live verification; it is
not claimed in 0.2.0.

## Build and verify

Requires Clang 16+ and Blood `0.0.28` (pinned in `package.blood`, TOML
dependency locked in `package.lock`).

```sh
blood check
blood test --show-output          # VM engine
blood test --engine native        # native engine
blood lint
blood build -o target/bloodjev
```

Current result on Linux x86_64: 130/130 tests on both engines, 0 lint findings,
clean build (recorded in Taskledger run-0002, see [docs/compatibility.md](docs/compatibility.md)).

## Quickstart

```sh
# offline contract tooling (no credentials, no network)
target/bloodjev validate my-contract.toml
target/bloodjev compile my-contract.toml
target/bloodjev provider-info

# decide through the real pipeline with provenance-labeled fixtures
target/bloodjev demo bloodguard --case safe-read --provider fixture

# machine-readable decide (exit 0 accept, 3 policy rejection, 2 usage, 1 execution)
target/bloodjev decide contract.toml --provider fixture --decision billing --state state.json
```

Contract example:

```toml
[pyjev]
schema = 2

[decision.billing]
type = 'noul'
question = 'Is this message about billing?'
model = 'jev-latest'
policy = 'gate'

[policy.gate]
type = 'probability'
at_least = 0.9
```

Machine mode emits exactly one JSON object on stdout; diagnostics go to stderr;
no ANSI escapes appear in JSON.

## Generated demo reports

All eight demos are offline and deterministic; each prints a report with
fixture provenance. The BloodVision flagship embeds a synthetic 64x48 workbench
image and renders validated overlays in a self-contained SVG:

```sh
target/bloodjev demo bloodvision --case red-component --provider fixture
```

Output (abridged): a report header with provenance, the five question judgments,
and an SVG whose `rect` coordinates map the documented normalized box
(0.1875..0.6875 x 0.21..0.67) to the exact pixel rectangle `x=12 y=10 width=32
height=22` of the known-geometry fixture image. See [docs/showcase.md](docs/showcase.md)
for every case and its expected outcome.

## Security

Model output is data. It is never executed, never becomes markup (all rendering
escapes text), and never overrides deterministic authorization. See
[docs/security-model.md](docs/security-model.md) for the threat model, the
BJ-017 gate decision, credential rules and the failure taxonomy. Probabilistic
screening (BloodSentinel) is defense-in-depth, not a security boundary.

## Documentation

| Document | Contents |
|---|---|
| [docs/architecture.md](docs/architecture.md) | modules, invariants, execution flow |
| [docs/system-one-conformance.md](docs/system-one-conformance.md) | protocol conformance matrix against the pinned OpenAPI schema |
| [docs/security-model.md](docs/security-model.md) | threat model, live gate decision, remediation task |
| [docs/fixture-provenance.md](docs/fixture-provenance.md) | fixture kinds, manifests, asset provenance |
| [docs/api-cli.md](docs/api-cli.md) | library API and CLI reference |
| [docs/showcase.md](docs/showcase.md) | showcase index with expected outputs |
| [docs/compatibility.md](docs/compatibility.md) | historical evidence and current results |
| [docs/release-notes-0.2.0.md](docs/release-notes-0.2.0.md) | proposed 0.2.0 notes and remaining risks |
| [docs/package-installation.md](docs/package-installation.md) | verified local consumption, blocked registry publication, native dependencies and platform support |
| [CHANGELOG.md](CHANGELOG.md) | change log |

## Limitations

- Live HTTPS is blocked: every available Blood TLS package declares itself
  unaudited and not for production. The complete live path exists and fails
  closed with zero network calls; see the remediation task
  `typesafe-live-security`.
- The JSON Schema support is a documented bounded subset; `pattern`, `$ref` and
  composition keywords are rejected explicitly (no audited regex engine).
- Multipart request bodies and `Asset.part` are rejected; inline base64 assets
  are supported.
- A separate example package cannot import BloodJev yet: Blood package tooling
  installs published `source: .Blood` dependencies and BloodJev is not
  published. The eight demos are the verified in-repo consumers.
- Bundle fingerprints follow pinned PyJev semantics; 0.1.0 fingerprint fixtures
  are unchanged.

## License

Apache-2.0. The synthetic workbench image fixture is original generated content
under the same license ([tests/fixtures/system_one/ASSETS.md](tests/fixtures/system_one/ASSETS.md)).
