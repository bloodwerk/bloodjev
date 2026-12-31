# BloodReplay: reproducible AI decisions

Offline replay of recorded evaluation evidence with contract identity checks
and separate, explicit policy reevaluation. BloodReplay stays offline by
design: it refuses live mode even when other applications support it, and
exact replay never contacts the network.

## Real input

One JSON document via `--input FILE` or `--context JSON`
(`apps/bloodreplay/sample-evidence.json`, with the matching
`apps/bloodreplay/sample-contract.toml`):

- `contract` (string, required, max 65536 bytes): the contract TOML the
  records were produced with.
- `records` (string, required, max 65536 bytes): JSONL evidence records as
  produced by `bloodjev decide … --record FILE` (see
  `docs/evidence-recording.md`).

## Commands

```text
# offline: replay local evidence with identity checks
bloodjev demo run bloodreplay --case custom --provider fixture \
  --input apps/bloodreplay/sample-evidence.json

# generate real evidence for a contract first
bloodjev decide contract.toml --provider fixture --decision NAME \
  --state state.json --record records.jsonl

# canned fixture cases (accepted/rejected replay, stricter reevaluation,
# corrupted record, unknown version, mismatched contract)
bloodjev demo run bloodreplay --case accepted-replay --provider fixture
```

## Expected output shape

A report with the contract fingerprint check result, the per-record replay
outcomes (`record <id> -> <status>`), and the note that reevaluation is a
separate explicit operation. Exactly zero transport calls.

## Input limits and errors

Limits above; malformed JSONL fails with `input.corrupt_record`, missing
fields with `input.missing_contract` / `input.missing_records`, a wrong
contract with `contract fingerprint mismatch for <decision>`. Corrupt,
unknown-version and mismatched records are rejected, never repaired. Live
mode is refused (`bloodreplay.stays_offline`).

## Privacy and cost

Everything runs locally: records and contracts are read from the document you
pass and never uploaded. Records can contain judgment values and identity
hashes but never credentials (see `docs/evidence-recording.md`). There are no
provider calls and therefore no cost.
