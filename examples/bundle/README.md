# SDK example: atomic bundle evaluation

Evaluates a compiled bundle with policy bindings in one request. Rejection is
atomic: one rejected child rejects the bundle, and the diagnostics carry
names and dispositions only, never judgment values.

## Sample input

`sample.txt` holds the contract and state used by the example.

## Commands

```text
# offline: run the example against the scripted transport
blood test 'example bundle evaluates atomically through one request'

# live: inject a profile-backed client (JevClient.from_profile); live calls
# are blocked while the transport gate is closed in 0.3.0
```

## Expected output shape

`accepted: <n> named judgments (one request, atomic)` or
`rejected: <n> child diagnostics (atomic; no actionable values)`.

## Input limits and errors

Contracts are compiled and validated first (`compile_contract`); the
decision name must match exactly (no silent model or decision substitution).
Exactly one request per bundle, never per question.

## Privacy and cost

A live call sends the full bundle state to the provider: one request per
bundle. Provider pricing is external to BloodJev; no cost claims are made.
