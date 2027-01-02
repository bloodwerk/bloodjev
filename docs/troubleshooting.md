# Troubleshooting

Symptom-oriented guidance for the common failure classes. Every error is a
typed code; nothing is retried silently.

## Exit codes

| Code | Meaning | Typical causes |
|---|---|---|
| 0 | accepted / success | |
| 1 | execution or I/O failure | fixture read failure, transport failure, provider error |
| 2 | usage, contract, capability or identity error | bad flags, invalid contract, wrong provider, identity mismatch |
| 3 | policy rejection | deterministic policy said no (this is a result, not a fault) |

## Command problems

- `usage: bloodjev <command> [options]` - the parser refused the flags.
  Unknown flags, duplicates, empty values and colliding input sources
  (`--context`/`--input`/`--stdin`) are rejected before any work.
- `input exceeds the documented limit` - inputs are bounded (question 4096,
  context 65536 bytes, choices 2..255 of 256 bytes, image 4 MiB). Split the
  input; BloodJev does not chunk requests.
- `input is not valid UTF-8` - input files must be UTF-8 JSON/TOML text.
- `corrupt evidence record` - the JSONL evidence is malformed or truncated;
  records are rejected as a whole and never repaired.

## Decision problems

- `no fixture matched` style failures - fixture execution matches canonical
  request identity exactly. Regenerate the fixture for your request or use
  the exact sample input; there is no fuzzy matching and no fallback.
- `contract fingerprint mismatch` (replay) - the record was produced with a
  different contract; this is intentional and never overridden.
- `model-conflict` - an explicit `--model` disagrees with the contract model.
  Remove one of the two; BloodJev never substitutes.
- `policy is incompatible with the judgment type` - probability policies
  apply to Noul; confidence policies to Choice/Score/Box.

## Live problems

- `provider typesafe is unavailable: live transport is security-gated` - the
  BJ-017 gate is closed in the v0.4.0 prerelease. This is expected; nothing is
  broken. Live activation requires separate maintainer approval and evidence.
- `auth login is blocked before reading the key` - login preflight remains
  closed until local-only credential import is separately approved.
- `studio browser server is blocked` - see [docs/studio.md](studio.md); use
  the terminal playground fallback.
- `credential.unavailable` - the live send boundary found no
  `BLOODJEV_API_KEY`. The failure happens before any connection.
- `transport.request_rejected`, `transport.tls_rejected` - the bounded
  transport refused the request or the server certificate; details are
  bounded and sanitized.

## Playground

- `error: ... (inputs retained)` - the call failed but the session state is
  intact; use `:show` to inspect it. `:cancel` arms a zero-request
  cancellation for the next `:execute`.
- `consent required: ... (zero requests)` - live image transfer needs
  `:confirm-upload yes` first.

## Getting more evidence

Run the suites and read the exact command output:

```text
blood check
blood test --show-output
blood lint
./scripts/secret-scan.sh
./scripts/inspect-dist.sh
```

[docs/testing-and-ci.md](testing-and-ci.md) lists the layers and counts;
failures are reported with the exact command, test name and count.
