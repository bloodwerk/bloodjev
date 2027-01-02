# Application integration guide

How to embed BloodJev in your own application. The rules from
[docs/security-model.md](security-model.md) apply to every integration:
model output is data, authority is deterministic, and no live call happens
without explicit selection.

## The integration surface

- **SDK facade** (`bloodjev.JevClient`): `noul`, `choice`, `score`, `box`,
  `evaluate`, `evaluate_bundle`, `models`, `from_profile`, `with_transport`.
  See [examples/](../examples/) for six minimal consumers.
- **CLI**: a process-per-command interface with one JSON object on stdout and
  diagnostics on stderr ([docs/api-cli.md](api-cli.md)).
- **Applications** ([apps/](../apps/)): reference implementations that keep
  input parsing, contract construction, client call, deterministic policy and
  presentation separate.

## Consumer package setup

A consumer package outside this repository needs a shared workspace, a path
dependency with the transitive capability grants, and the TLS layers provided
at its own root. The exact, verified manifest shape is in
[docs/package-installation.md](package-installation.md). Registry
installation is blocked in 0.3.0.

## Integration rules

1. **Select the provider explicitly.** Never infer live from the presence of
   credentials. Offline (scripted/fixture) is the default.
2. **One call per decision.** The facade never retries, falls back or
   discovers models implicitly; budget accordingly and surface the provider
   call count to users.
3. **Keep authority deterministic.** Treat every judgment as untrusted data;
   map it through your own typed policy and allowlists. A probability never
   grants permission (see `apps/bloodguard/` for the reference pattern).
4. **Fail closed.** Match on the typed error variants; never parse error
   strings. Invalid input, malformed wire data and unknown results are
   errors, not partial successes.
5. **Mind the data you send.** Live calls transmit question, context and
   (with consent) images. Keep contexts minimal and free of secrets; see
   [docs/image-upload.md](image-upload.md).
6. **Record only what you mean to keep.** Evidence recording is explicit and
   opt-in; metadata-only records never carry raw state or credentials
   ([docs/evidence-recording.md](evidence-recording.md)).

## Example skeleton

```blood
let steps: Vec<bloodjev.ScriptedStep> = []   // or a live transport behind the gate
let client = bloodjev.JevClient.with_transport(bloodjev.Transport.Scripted(bloodjev.ScriptedTransport.new(steps)))
let policy = bloodjev.PolicyContract { name: "floor", kind: .ProbabilityAtLeast, threshold: 0.9 }
match bloodjev.JevClient.noul(mut client, question, context, .None, .Some(policy)) {
    .Ok(.Accepted(judgment)) => /* your deterministic dispatch */,
    .Ok(.Rejected(reason)) => /* your safe default */,
    .Ok(.Ungated(judgment)) => /* informational only: you own the decision */,
    .Err(error) => /* typed error handling; nothing was retried */,
}
```

## Testing your integration

Use the injected scripted transport to test every path, including malformed
responses, transport failures and cancellation, without network access. The
repository's own suites are the reference (`src/client.blood`,
`examples/`, `apps/*/main.blood`).
