# Terminal playground

`bloodjev playground` is an explicit, line-oriented terminal session over the
`JevClient` SDK facade (BJ3-009). It is a control surface for trying typed
decisions: every input is a command, and nothing executes until `:execute`.
The web browser Studio is blocked (see [docs/studio.md](studio.md)); this
terminal session is the documented fallback and includes `:status` and offline
`:validate`.

## Providers

```text
# offline: replay a local JSONL response script (synthetic values)
bloodjev playground --provider script --input responses.jsonl

# live: explicit live selection only; the transport gate stays closed in 0.3.0
bloodjev playground --provider typesafe [--profile NAME]
```

The script format is one step per line: `{"status":200,"response":{...}}` or
`{"fail":"timeout"|"cancelled"|"io"}`. Script values are synthetic stand-ins,
never model output. Commands are read from standard input (type or pipe them,
end with Ctrl-D).

## Controls

`:kind noul|choice|score|box`, `:question TEXT`, `:context TEXT`,
`:choices a,b,c`, `:image FILE`, `:model ID`, `:policy 0.9|none`,
`:confirm-upload yes`, `:cancel`, `:execute`, `:export contract`,
`:export evidence`, `:show`, `:status`, `:validate`, `:clear`, `:quit`.
Score uses the documented
two-level minor/major legend. Settings are session commands; the provider is
fixed at startup (`--provider`, `--profile`, `--model`). `:status` displays
provider, live gate, credential source presence (never a value) and budget.
`:validate` compiles the current contract offline and prints its fingerprint
with zero requests.

## Guarantees

- Explicit execution: only `:execute` makes a provider call. Editing inputs or
  the model never executes and never discovers models.
- Validation before network: missing or oversized inputs are refused with
  `zero requests` before any call is made.
- Request budget: every execute reports `request count: 1 (this call)` and the
  running session total. Bundles and primitives are always exactly one call.
- Cancellation: `:cancel` stops the next execute before it is sent (zero
  requests); transport-level cancellation is reported as a typed failure.
- Retained inputs: failed and cancelled calls never clear the session.
- Upload consent: a live box execute requires `:confirm-upload yes` first and
  names the file that would be uploaded.
- Sanitized exports, only on explicit request: `:export contract` writes the
  nonsecret decision spec; `:export evidence` appends a metadata-only evidence
  record (identities and codes only, never raw state, judgment values or auth
  headers). Exports land in `artifacts/playground/`.
- Provenance and safe latency: every execute labels its provider and a rounded
  latency; raw auth headers are never displayed.

## Limits

Question 4096 bytes, context 65536 bytes, 2..255 choices of 256 bytes each,
image 4 MiB (PNG/JPEG, validated before any request).
