# BloodJev

BloodJev is a native Blood MVP for a bounded subset of PyJev semantics. It validates and compiles TOML contracts offline, computes deterministic decision fingerprints, evaluates local policies, and exposes a deterministic fake provider through a JSON CLI.

## Support status

Supported in this MVP:

- Schema 1 and schema 2 TOML parsing and validation.
- Noul, Choice, and Score contracts, typed results, and deterministic fingerprints.
- Inclusive confidence and Noul probability policies.
- One-shot fake-provider execution with pre-call capability checks, no retries, and no provider fallback.
- Offline `validate`, `compile`, `provider-info`, and fake-backed `decide` commands.

Live TypeSafe and Liquid providers are unavailable. The available Blood HTTP/TLS packages are marked unaudited and not for production, and no mock HTTP transport was found. BloodJev does not read provider credentials or make network requests. See [compatibility and readiness evidence](docs/compatibility.md).

This is not a full PyJev replacement. Automatic `.pyjev.toml` discovery and `PYJEV_CONFIG` precedence, bundles, Box, state-schema validation, JSONL recording, live providers, and evaluation-quality exit code 4 are outside this MVP.

## Build and verify

The package pins Blood `0.0.28` in `package.blood` and locks its TOML dependency in `package.lock`.

```sh
blood check
blood test --show-output
blood test --engine native --show-output
blood lint
blood build -o target/bloodjev
```

The native executable requires the Blood toolchain's supported native build environment. The implementation and verification evidence are recorded in Taskledger and `docs/compatibility.md`.

## Platform and runtime

The native build and tests were verified only on Linux x86_64 under WSL2. No Windows, macOS, or other target is claimed. The end-user BloodJev runtime has no Python dependency; Python is not used to run the executable.

## CLI

```text
bloodjev validate FILE|-
bloodjev compile FILE|-
bloodjev provider-info
bloodjev decide FILE|- --provider fake --decision NAME
```

`FILE` is an explicit path. `-` reads stdin. The CLI does not search parent directories or environment variables for a configuration file.

Successful validation and compilation emit JSON on stdout. `compile` emits schema and named decision fingerprints in canonical name order. `provider-info` reports only the local fake provider and its primitive and size limits. `decide` requires an explicit decision name and `--provider fake`.

The fake provider is deterministic and is not a model. Noul returns the fixed local value `0.5`. Choice uses a uniform distribution and selects the first canonical option label. Score uses a uniform distribution over the ordered levels. Do not treat fake results as real judgments.

Command errors emit diagnostics on stderr and no success JSON on stdout. A policy rejection is a JSON decision result on stdout and deliberately omits the actionable judgment value.

| Exit code | Meaning |
| --- | --- |
| `0` | Success |
| `1` | I/O or fake execution failure |
| `2` | Usage, contract, or capability error |
| `3` | Named policy rejection |

## Examples

```sh
./target/bloodjev validate path/to/contract.toml
cat path/to/contract.toml | ./target/bloodjev compile -
./target/bloodjev provider-info
./target/bloodjev decide path/to/contract.toml --provider fake --decision answer
```

A policy rejection exits with code `3` and prints only its stable reason. There are no live-provider credentials or network fallbacks.

## Verification

The final package-root checks passed: `blood check` (check-0192), VM tests 38/38 (check-0193), native tests 38/38 (check-0194), `blood lint` with 0 findings (check-0195), and native build (check-0196). Native CLI subprocess coverage is recorded in check-0197, including fake-only provider info, deterministic compile ordering, Choice and Score execution, Unicode and space-containing file paths, stdin, malformed-contract stderr/exit handling, and policy rejection without a result value.

The full compatibility record and transport blockers are in [docs/compatibility.md](docs/compatibility.md).

## License

BloodJev is licensed under Apache-2.0. See [LICENSE](LICENSE).
