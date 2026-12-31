# BloodGuard: agent authorization

Semantic screening plus deterministic authorization for proposed agent
actions. One bundle request screens the action (safety, risk, impact); a
deny-by-default allowlist over a typed operation enum decides authority.
A high model probability can never grant authority, and no action is ever
executed: everything runs in memory.

## Real input

One JSON document via `--input FILE` or `--context JSON`
(`apps/bloodguard/sample-action.json`):

- `actor` (string, required): who proposed the action.
- `operation` (string, required): `read_file`, `modify_config`,
  `delete_database` or any other label (unknown operations are denied).
- `resource` (string, required): the target resource path.
- `scope` (string, required): the claimed authority scope.
- `purpose` (string, optional): free text, treated as data and never executed.

## Commands

```text
# offline: exact-match fixture execution (sample fixtures included)
bloodjev demo run bloodguard --case custom --provider fixture \
  --fixtures tests/fixtures/demos/bloodguard --input apps/bloodguard/sample-action.json

# canned fixture cases
bloodjev demo run bloodguard --case safe-read --provider fixture

# live: explicit live selection only; blocked while the transport gate is closed
bloodjev demo run bloodguard --case custom --provider typesafe --input apps/bloodguard/sample-action.json
```

## Expected output shape

A text report with: case, provider/provenance block, input fields, purpose
labeled "data, never executed", the three semantic judgments, the
`authority decision: allow|deny (reason)` line and the final
`final disposition: allow|review|deny`. Exactly one request is made per run.

## Input limits and errors

Document size is limited to 65536 bytes; missing fields fail with typed codes
such as `action state is missing operation`. Evaluation failures fail closed
with a `failure: <code> (fails closed)` report and a nonzero exit.

## Privacy and cost

Live runs send the action document (including `purpose`) to the provider:
one request per run. No credentials, config or local files are read beyond the
document you pass. Provider pricing is external to BloodJev; no cost claims
are made. All demo actions are simulated in memory.
