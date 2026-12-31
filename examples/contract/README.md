# SDK example: contract-driven evaluation

Evaluates a compiled contract decision with documented model selection:
explicit override, then contract model, then profile default. A conflicting
explicit model is a typed error, never a silent substitution.

## Sample input

`sample.txt` holds the contract and state used by the example.

## Commands

```text
# offline: run the example against the scripted transport
blood test 'example evaluate honors documented model selection'

# live: inject a profile-backed client (JevClient.from_profile); live calls
# are blocked while the transport gate is closed in 0.3.0
```

## Expected output shape

`evaluated: noul <p> (policy applied by the caller)`,
`accepted: noul <p>` / `rejected: <code>` with a policy, or a typed
`.InvalidInput { reason: "model-conflict" }` for conflicting models.

## Input limits and errors

The contract is compiled and validated first; unknown decisions are typed
errors (`.InvalidInput { reason: "unknown-decision" }`). Policy application is
deterministic and never grants authority. Evidence recording is explicit and
opt-in (see `docs/evidence-recording.md`).

## Privacy and cost

A live call sends the decision state to the provider: one request per call.
No credentials or config are read beyond the selected profile. Provider
pricing is external to BloodJev; no cost claims are made.
