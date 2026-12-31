# BloodAudit: semantic repository quality report

Read-only scan of a selected local directory with recorded diagnostics and
semantic quality observations. Deterministic findings come from a recorded
diagnostics file (never synthesized); semantic scores are labeled
observations with no line-level claims. The scan excludes hidden files and
symlinks and never recurses outside the selected root.

## Real input

One JSON document via `--input FILE` or `--context JSON`
(`apps/bloodaudit/sample-scan.json`):

- `sample` (string, required, max 4096 bytes): the local directory to scan.
- `note` (string, optional): free text, shown as data.

## Commands

```text
# offline: exact-match fixture execution (sample fixtures included)
bloodjev demo run bloodaudit --case custom --provider fixture \
  --fixtures tests/fixtures/demos/bloodaudit --input apps/bloodaudit/sample-scan.json

# canned fixture cases
bloodjev demo run bloodaudit --case problem-sample --provider fixture

# live: explicit live selection only; blocked while the transport gate is closed
bloodjev demo run bloodaudit --case custom --provider typesafe --input apps/bloodaudit/sample-scan.json
```

## Expected output shape

A Markdown report with the scan scope note ("reads restricted to this root"),
the deterministic findings section ("recorded, never synthesized"), the
semantic observations (clarity, error handling, maintainability on a 0..2
rubric) and the review recommendation. Exactly one request per run.

## Input limits and errors

The scan is bounded (depth, file count and file size caps) and read-only;
oversized or unreadable files are skipped with stated reasons. Missing
`sample` fails with `input.missing_sample`; scans outside the root are
refused. Semantic failures fail closed.

## Privacy and cost

Local files are read but never uploaded in offline runs. A live run sends the
extracted semantic context to the provider (one request); file contents are
never uploaded wholesale and there is no arbitrary directory upload.
Provider pricing is external to BloodJev; no cost claims are made.
