# SDK example: typed choice classification

Classifies a question over a fixed label set and returns the typed choice
with its confidence and distribution. The application owns dispatch: the SDK
never invokes handlers.

## Sample input

`sample.txt` holds the question, context and label set.

## Commands

```text
# offline: run the example against the scripted transport
blood test 'example choice classifies over a fixed label set'

# live: inject a profile-backed client (JevClient.from_profile); live calls
# are blocked while the transport gate is closed in 0.3.0
```

## Expected output shape

`classified: <label> confidence=<c> (dispatch is application-owned)`.
Empty or duplicate choice sets are refused before any request
(`.InvalidInput`).

## Input limits and errors

2..255 unique, nonempty choices (256 bytes each at the CLI layer). Typed
`ClientError` variants cover config, credential, gate, transport, API, wire
and policy failures; the call is never retried.

## Privacy and cost

A live call sends the question, context and label set to the provider: one
request per call. Provider pricing is external to BloodJev; no cost claims
are made.
