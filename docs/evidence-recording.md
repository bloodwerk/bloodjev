# Evidence recording, privacy and observability

This document describes how BloodJev stores evaluation evidence, what is and is
not persisted, and which guarantees are intentionally not claimed. The schema
and identity semantics are the legacy BloodJev JSONL schema (`version: 1`,
`record_id` derived from canonical semantic content) and remain unchanged; any
future schema change needs a new version and a backward-compatible reader.

## Where records live

Records are JSONL files at an operator-chosen relative path (for example
`records/decisions.jsonl`). Absolute paths and `..` segments are rejected
(`PathNotAllowed`), so record locations always stay inside the working
directory. BloodJev never writes records on its own: live execution does not
persist raw input or output by default. The CLI surface is `decide --record
FILE` (supported for `--provider fixture` and `--provider typesafe`; the
legacy `fake` provider stays byte-compatible and refuses recording).

## Persistence is explicit and opt-in

Persisting evidence requires calling `append_record` explicitly, or passing
`--record FILE` to `bloodjev decide`. Record writing separates three decisions
that all default to the safe option:

- `RecordMode.MetadataOnly` (default): no judgment values are written.
- `Values`: judgment values are written only with this explicit mode.
- `record_state: false` (default): raw state is excluded; `true` stores the
  state payload verbatim.

`decide --record FILE` writes a `Values` record per run (judgment values and
identities, never raw state or credentials) and prints one safe log line on
stderr. There is no redaction engine behind `Values` mode: an explicitly
recorded payload is stored as provided. This is a deliberate tradeoff, because
exact replay and policy reevaluation need the recorded values; a redacted
record cannot reproduce data it does not contain. Operators who need redaction
must redact before recording.

## Identity domains are credential-free

`record_id`, `request_identity` and `state_identity` are SHA-256 digests of
canonical JSON, so credential-like material nested in state, headers or traces
never appears in them. Credentials are never part of any identity domain and
must never be passed into record fields.

## Bounds, locking and truncation

- Per-record bound: `MAX_RECORD_LINE_BYTES` (64 KiB) at write, append and read.
- Whole-file bound: `MAX_RECORD_BYTES` (4 MiB) per record file.
- Record-count bound: `MAX_RECORD_LINES` (10000) per file.
- Appends take an exclusive lock on `<path>.lock` around the
  read-append-replace cycle, so concurrent recorders never drop lines. Writes
  use atomic replacement (partial documents cannot be read); durability across
  power loss is not claimed (`fsync` is not performed).
- Reader policy for damaged files: strict and typed. A malformed or truncated
  line fails the whole read with the typed parse error (`MalformedLine`)
  instead of being silently dropped, because appends use atomic replacement
  and a partial final line indicates real corruption.

## Replay and reevaluation stay separate

`replay_exact` is pure and deterministic; it never contacts the network and
never recomputes policy. `reevaluate_policy` applies a policy to separately
authorized raw judgment evidence and writes a NEW record linked to the source
through `reevaluation_of`; the source record is never modified.

## Hashes are not signatures

Record and identity hashes provide determinism and equality checks only. They
are not signatures and do not provide tamper resistance or authorship proof.

## Safe logs

`safe_log_line` emits exactly operation, provider, result category, latency and
request count. Remote bodies, headers, judgments and state are excluded by
construction. Use it for operational logging; use records for evidence.
