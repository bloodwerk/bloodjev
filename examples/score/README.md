# SDK example: typed score with a policy threshold

Scores a question over a documented level legend. The typed score is the
distribution's expected level, so a score that contradicts its own
probabilities is rejected as malformed wire output rather than normalized.

## Sample input

`sample.txt` holds the question, context, legend and threshold.

## Commands

```text
# offline: run the example against the scripted transport
blood test 'example score returns the typed expected level'

# live: inject a profile-backed client (JevClient.from_profile); live calls
# are blocked while the transport gate is closed in 0.3.0
```

## Expected output shape

`accepted: score value=<v> (policy passed)`,
`rejected: probability_below_minimum (policy failed closed)`, or
`score: value=<v> confidence=<c> (informational)` without a policy.

## Input limits and errors

2..10 unique levels. Score values outside the legend range, inconsistent
distributions and out-of-range confidences fail closed (`.Wire`,
`.InvalidInput`); nothing is retried.

## Privacy and cost

A live call sends the question, context and legend to the provider: one
request per call. Provider pricing is external to BloodJev; no cost claims
are made.
