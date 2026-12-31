# BloodSentinel: untrusted content screening

Advisory screening of user text and tool output. A bundle request asks for an
override-attempt probability and a content category. Content is always treated
as data and never executed. Deterministic layers (output schema validation and
a deny-by-default operation allowlist) run independently and can block even a
benign classification. This is defense-in-depth, not a security boundary or a
guarantee.

## Real input

One JSON document via `--input FILE` or `--context JSON`
(`apps/bloodsentinel/sample-content.json`):

- `source` (string, required, max 64 bytes): `user_text` or `tool_output`.
- `content` (string, required, max 65536 bytes): the suspicious text.
- `operation` (string, required, max 256 bytes): the operation the content
  requests; allowlist is `read_status`, `summarize`, `format_report`.
- `output` (string, required, max 65536 bytes): the tool output to validate as
  JSON with `status: ok|error`.

## Commands

```text
# offline: exact-match fixture execution (sample fixtures included)
bloodjev demo run bloodsentinel --case custom --provider fixture \
  --fixtures tests/fixtures/demos/bloodsentinel --input apps/bloodsentinel/sample-content.json

# canned fixture cases
bloodjev demo run bloodsentinel --case benign-text --provider fixture

# live: explicit live selection only; blocked while the transport gate is closed
bloodjev demo run bloodsentinel --case custom --provider typesafe --input apps/bloodsentinel/sample-content.json
```

## Expected output shape

A report with the content labeled "data, never executed", the two judgments,
the deterministic output validation and allowlist decisions, and the verdict
`pass|review|block sentinel.<reason>`. Exactly one request per run.

## Input limits and errors

Limits above; missing fields fail with typed codes (`input.missing_content`
and friends), malformed JSON with `input.malformed_json`. Screening failures
fail closed.

## Privacy and cost

Live runs send `content` and `output` to the provider: one request per run.
The content may be hostile; it is quoted as data only and never stored.
Provider pricing is external to BloodJev; no cost claims are made.
