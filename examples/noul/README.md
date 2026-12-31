# SDK example: typed noul judgment

The smallest possible BloodJev SDK consumer: one question, one context, one
typed probability result, and an optional policy that turns the probability
into a deterministic disposition.

## Sample input

`sample.txt` holds the question and context used by the example.

## Commands

```text
# offline: run the example against the scripted transport
blood test 'example noul runs offline through the scripted transport'

# live: inject a profile-backed client (explicit live selection; the
# transport gate stays closed in 0.3.0, so live calls fail closed)
#   let client = JevClient.from_profile("personal", .None)?
#   example_noul(mut client, question, context, .Some(policy))
```

## Expected output shape

`accepted: noul probability=<p> (policy passed)`,
`rejected: probability_below_minimum (policy failed closed)`, or
`judgment: noul probability=<p> (informational; the application decides)`
without a policy. Errors are typed `ClientError` values.

## Input limits and errors

Questions and context are bounded by the transport request limits (question
4096 bytes, context 65536 bytes at the CLI layer). Config, credential,
security-gate, transport, API, wire and policy failures are distinct error
variants; nothing is retried or substituted.

## Privacy and cost

A live call sends the question and context to the provider: one request per
call. No credentials or local files are read beyond the profile you select.
Provider pricing is external to BloodJev; no cost claims are made.
