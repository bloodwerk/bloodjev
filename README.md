# BloodJev

BloodJev is a native Blood decision library, CLI and SDK. It compiles typed
TOML decision contracts offline, computes deterministic fingerprints, executes
deterministically through fixture or fake providers (and, behind the security
gate, the TypeSafe live API), applies caller-owned policy, and records
replayable evidence. Probabilistic intelligence, deterministic execution:
model output is untrusted data, never authority.

## Status vocabulary

Every claim in this repository uses one of five labels:

| Label | Meaning |
|---|---|
| implemented | the code exists and is exercised by the test suite |
| offline verified | verified against local fixtures/fakes with no network |
| live verified | verified against the live provider with recorded evidence |
| blocked | cannot proceed until a named approval or condition exists |
| experimental | usable but explicitly not covered by compatibility claims |

## Support matrix

| Capability | Status | Evidence |
|---|---|---|
| Contract compile/validate/fingerprints (Noul/Choice/Score/Box/Bundle) | offline verified | upstream goldens in `src/contracts/`, `blood test` |
| System One codec (POST /v1/systemone, GET /v1/models) | offline verified | [docs/system-one-conformance.md](docs/system-one-conformance.md), pinned `docs/spec/typesafe-openapi.json` |
| Profiles, config resolution, atomic config operations | offline verified | [docs/profiles.md](docs/profiles.md), `src/config/` |
| Credential abstraction (redacted `Secret`, memory store, login/logout) | offline verified | [docs/credentials.md](docs/credentials.md), `src/auth/` |
| Fixture provider (provenance-labeled, identity-matched) | offline verified | `src/fixture_provider.blood` |
| Fake provider (legacy deterministic) | offline verified | `src/providers.blood`, `src/engine.blood` |
| `JevClient` SDK facade (primitives, evaluate, bundle, models) | offline verified | `src/client.blood`, [examples/](examples/) |
| CLI: validate/compile/provider-info/decide/replay/demo/models/ask/classify/score/locate/init/auth/config/profile/doctor | offline verified | [docs/api-cli.md](docs/api-cli.md), `cli/tests.blood` |
| Explicit opt-in evidence recording (`decide --record`) | offline verified | [docs/evidence-recording.md](docs/evidence-recording.md) |
| Terminal playground | offline verified | [docs/playground.md](docs/playground.md) |
| Eight applications with real input and documented samples | offline verified | [apps/](apps/), [docs/showcase.md](docs/showcase.md) |
| External consumer package (facade import, offline decision, unrelated cwd) | offline verified | [docs/package-installation.md](docs/package-installation.md) |
| Deterministic CI, secret scanning, artifact inspection | offline verified | [docs/testing-and-ci.md](docs/testing-and-ci.md), `scripts/` |
| Verified bounded TLS transport (AWS-LC backend) | implemented, gate closed | [docs/transport-backend-adr.md](docs/transport-backend-adr.md), [docs/activation-plan.md](docs/activation-plan.md) |
| Live TypeSafe decisions and discovery | blocked | BJ-017 gate closed; approved budgeted checks ready in `src/transport/live_checks.blood`, maintainer-run evidence pending |
| Registry publication/install | blocked | no publish command in Blood 0.0.30; see [docs/package-installation.md](docs/package-installation.md) |
| Browser Studio | blocked | native listener capability unavailable; terminal fallback documented in [docs/studio.md](docs/studio.md) |
| Showcase runner and offline playground controls | offline verified | `bloodjev showcase`, `:status`, `:validate`; [docs/showcase.md](docs/showcase.md), [docs/playground.md](docs/playground.md) |
| Liquid provider parity | not in scope | follow-up only |

Fixture and demo values are **synthetic authored data**, never model output,
and every report says so. No production support is claimed: the live gate is
closed and live smoke evidence does not yet exist.

## Install and build

Linux x86_64 with glibc is the only tested platform. Blood 0.0.30 is pinned
in `package.blood`, `package.lock` and `workspace.blood`. The current source
is a v0.4.0 prerelease draft; the manifest stays at 0.3.0 while restricted
gates remain blocked ([docs/release-notes-0.4.0.md](docs/release-notes-0.4.0.md)).

```text
git clone <repository> bloodjev && cd bloodjev
blood check
blood test --show-output
blood test --engine native --show-output
blood lint
blood build bloodjev_cli.main -o ./target/bloodjev
```

Registry installation is blocked (no publication mechanism exists in the
toolchain). Verified local consumption from an external package, including
the workspace and capability requirements, is documented in
[docs/package-installation.md](docs/package-installation.md).

## Journey 1: offline decisions in one minute

No credentials, no network, exit codes 0 accepted, 3 rejected, 2 usage, 1
execution failure.

```text
./target/bloodjev provider-info
./target/bloodjev validate apps/bloodguard/sample-action.json
./target/bloodjev models list
./target/bloodjev ask --question "Is this a billing issue?" --context "My invoice is wrong."
```

`ask` and the quick commands use the deterministic fake provider offline.
Decisions through contracts use fixtures or fakes explicitly:

```text
./target/bloodjev decide apps/bloodguard/sample-action.json --provider fixture --decision action-screen \
  --fixtures tests/fixtures/demos/bloodguard
```

## Journey 2: your first SDK program

A complete external consumer package lives outside this repository; the
minimal program is:

```blood
let client = bloodjev.JevClient.with_transport(bloodjev.Transport.Scripted(...))
match bloodjev.JevClient.noul(mut client, "Is this a billing issue?", "My invoice is wrong.", .None, .None) {
    .Ok(.Ungated(judgment)) => /* application-owned decision */,
    ...
}
```

Six minimal SDK examples with READMEs, samples and tests are in
[examples/](examples/): noul, choice, score, box, atomic bundle, and
contract-driven evaluation with documented model selection.

## Journey 3: profiles and credentials

```text
./target/bloodjev config show
./target/bloodjev profile list
./target/bloodjev auth status
./target/bloodjev doctor
```

Credentials are never accepted as arguments. `auth login --stdin` is the only
automation input and is refused before any key read while the transport gate
is closed. The send boundary reads `BLOODJEV_API_KEY`; there is no key file
on disk. See [docs/credentials.md](docs/credentials.md) for storage
protection and provider-side key revocation guidance.

## Journey 4: your first live decision

**Blocked in the v0.4.0 prerelease.** The verified TLS transport is implemented and wired
behind the BJ-017 gate, which stays closed pending the permanent security
review ([docs/security-model.md](docs/security-model.md),
[docs/activation-plan.md](docs/activation-plan.md)). Selecting live fails
closed before any network, credential or request work:

```text
./target/bloodjev ask --question "Q" --context "c" --provider typesafe
# -> exit 2: provider typesafe is unavailable: live transport is security-gated
```

The approved budgeted live checks (discovery, one decision, four primitives,
one bundle, one consumer check) are ready and self-skip without a credential.
No live result is claimed anywhere in this release.

## Journey 5: applications and the playground

Eight applications take real input as one JSON document with documented
schemas and sample files:

```text
./target/bloodjev demo list
./target/bloodjev demo run bloodguard --case safe-read --provider fixture
./target/bloodjev demo run bloodsentinel --case custom --provider fixture --input apps/bloodsentinel/sample-content.json
```

Each app has a README with input schema, limits, expected output shape,
privacy and cost notes ([apps/](apps/), [docs/showcase.md](docs/showcase.md)).

The terminal playground executes only on explicit `:execute`, requires upload
consent for live image transfers, shows the request budget, and exports
sanitized evidence only on explicit request ([docs/playground.md](docs/playground.md)):

```text
./target/bloodjev playground --provider script --input responses.jsonl
```

The default-offline showcase runner and Studio status:

```text
./target/bloodjev showcase
./target/bloodjev studio   # exit 2: documented blocker; use playground
```
## Journey 6: recording and replay

```text
./target/bloodjev decide apps/bloodguard/sample-action.json --provider fixture --decision action-screen \
  --fixtures tests/fixtures/demos/bloodguard --record artifacts/records.jsonl
./target/bloodjev demo run bloodreplay --case custom --provider fixture --input apps/bloodreplay/sample-evidence.json
```

Recording is explicit and opt-in; records hold identities, codes and
judgment values (documented tradeoff) and never raw state or credentials
([docs/evidence-recording.md](docs/evidence-recording.md)).

## Data sent to the service and costs

Offline commands send nothing anywhere. A live call (once the gate opens)
sends the question, context and, only with explicit consent, the image asset
to `https://api.typesafe.ai` exactly once per decision or bundle; there are
no retries, redirects, fallbacks or implicit discovery calls. Provider
pricing is external to BloodJev and no cost claims are made; each command
reports its provider call count.

## Documentation

| Document | Contents |
|---|---|
| [docs/api-cli.md](docs/api-cli.md) | API and CLI reference |
| [docs/profiles.md](docs/profiles.md) | profile schema and resolution |
| [docs/credentials.md](docs/credentials.md) | credential storage and revocation |
| [docs/contract-execution.md](docs/contract-execution.md) | contract execution guide |
| [docs/image-upload.md](docs/image-upload.md) | image input and upload consent |
| [docs/evidence-recording.md](docs/evidence-recording.md) | recording, replay, redaction |
| [docs/troubleshooting.md](docs/troubleshooting.md) | troubleshooting guide |
| [docs/application-integration.md](docs/application-integration.md) | integrating the SDK |
| [examples/](examples/) | six SDK examples |
| [docs/playground.md](docs/playground.md) | terminal playground |
| [docs/architecture.md](docs/architecture.md) | architecture and module map |
| [docs/security-model.md](docs/security-model.md) | security ADR and gate status |
| [docs/transport-backend-adr.md](docs/transport-backend-adr.md) | TLS backend decision record |
| [docs/compatibility.md](docs/compatibility.md) | compatibility matrix |
| [docs/testing-and-ci.md](docs/testing-and-ci.md) | test layers and CI |
| [docs/package-installation.md](docs/package-installation.md) | consumption and distribution |
| [docs/release-notes-0.4.0.md](docs/release-notes-0.4.0.md) | current prerelease notes and blockers |
| [docs/bj4-001-baseline.md](docs/bj4-001-baseline.md) | v0.4.0 baseline and traceability |
| [docs/bj4-002-credentials-decision.md](docs/bj4-002-credentials-decision.md) | credential backend decision and threat model |
| [docs/studio.md](docs/studio.md) | Studio blocker and terminal fallback |
| [docs/release-notes-0.3.0.md](docs/release-notes-0.3.0.md) | previous release notes |
| [docs/handoff.md](docs/handoff.md) | final handoff and remaining work |

## Limitations

- Live transport is implemented but gated closed; no live behavior is
  verified or claimed.
- Registry publication and `blood pkg add bloodjev` installation are blocked
  (no publish command exists in the pinned toolchain).
- Linux x86_64/glibc only; other platforms are untested and unsupported by
  claim.
- Fixture demo values are synthetic; they are not model output.
- No production support, no SLA, and no security guarantee is claimed.

## License

Apache-2.0. See [LICENSE](LICENSE). The vendored `tls`/`tls.awslc` packages
carry their own licenses ([docs/tls-vendor-provenance.md](docs/tls-vendor-provenance.md)).
