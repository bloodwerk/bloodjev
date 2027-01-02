# Security model

BloodJev 0.2.0 security boundaries, the BJ-017 transport gate decision, and the
rules every code path must keep.

## Principles

- Model output is untrusted data. It is never executed, never treated as code,
  never used as a function name, and never passed to a shell.
- Deterministic code owns facts, rules, control flow and dispatch. Semantic
  screening is defense in depth, not a security boundary or a guarantee.
- One logical evaluation produces at most one transport request. Offline
  validation, replay, invalid state, missing capability and denied authority
  produce zero network calls. There are no retries and no provider fallback.
- Credentials never enter contract identity, fingerprints, pure encoding,
  recordings or captured transport requests. Captured headers are redacted
  (`Authorization`, `Proxy-Authorization`, `Cookie`, `Set-Cookie`,
  `X-Api-Key`, `Api-Key`, `X-TypeSafe-Api-Key` -> `[redacted]`).
- Live credentials are read only on explicit live execution, from a documented
  environment variable (`TYPESAFE_API_KEY` or the contract `api_key_env`), never
  from ordinary CLI arguments.
- Endpoints are restricted to the documented HTTPS origin
  (`https://api.typesafe.ai`). Transport endpoint validation rejects plain
  HTTP, embedded credentials, query strings and path traversal. Redirects are
  not followed. Secrets are never forwarded to another origin.
- TLS verification is never weakened. There is no "accept any certificate"
  switch, no downgrade to HTTP, and no silent retry.

## BJ-017 live transport gate: NOT PASSED (0.3.0)

The brief's hard gate: "unaudited transport is not production-ready merely
because tests pass. Do not enable live provider by default or advertise
production support without documented security readiness and explicit authority
approval."

History: in 0.2.0 the live `typesafe` adapter shipped unavailable because the
candidate TLS stacks declared themselves unaudited (`taskledger check-0011`,
`blood pkg search`). The hardening task `typesafe-live-security` owned the
remediation: backend selection under explicit authority approval (q-0001),
the bounded transport and its full isolated probe matrix, credential handling
verification, and separately budgeted live checks.

0.3.0 resolution (recorded in [docs/transport-backend-adr.md](transport-backend-adr.md)
and [docs/activation-plan.md](activation-plan.md)):

- The maintainer approved backend Option B (AWS-LC-backed `tls.awslc`) as the
  verification-only transport (q-0001). Its pure-Blood TLS state machine,
  pinned prebuilt native crypto (SHA-256-verified archives) and memory-BIO
  shim passed the isolated section 7 matrix against local test servers
  (valid chain/hostname/SNI, wrong host, framing bounds, deadlines,
  cancellation, malformed and oversized responses).
- The maintainer approved the bounded live checks (q-0002): redacted
  discovery, one decision, the four primitives, one bundle and one consumer
  check, in two separately budgeted phases.
- `typesafe_send` now performs the verified exchange behind the gate
  constant: credential resolution happens only at the send boundary from
  `BLOODJEV_API_KEY` (typed `CredentialUnavailable` before any connection
  otherwise), system trust roots are required, and the origin is fixed to
  `https://api.typesafe.ai` with no redirects, retries, proxies or
  decompression.
- **The gate constant stays closed.** `TypesafeTransport.security_gate_passed`
  is a release constant, never a user-controlled bypass. The approved checks
  construct the gate-open transport inside the check harness only. The
  permanent product activation remains this task's decision: it requires the
  recorded live smoke evidence (the maintainer-run checks) and the security
  review. Until then every live path fails closed before any network,
  credential or request work, and no live result is claimed.

Tracked remediation: taskledger task `typesafe-live-security` continues to own
the permanent gate decision, the maintainer-run live evidence and any
production-support claim. The budgeted checks are ready in
`src/transport/live_checks.blood` and self-skip without a credential.

## Failure classification

Failures are distinguishable and never conflated:

| Class | Representation |
|---|---|
| Transport (timeout, I/O, TLS unavailable, oversized response) | `TransportFailure`, no HTTP status |
| Authentication (401/403) | `ApiFailureKind.Authentication` on a decoded API error |
| Rate limit (429) | `ApiFailureKind.RateLimit` |
| Server (5xx) | `ApiFailureKind.Server` |
| Protocol / request (other 4xx) | `ApiFailureKind.ClientRequest` |
| Malformed response | `WireError` from the codec |
| Policy rejection | `PolicyRejection`, no actionable value |
| Application authority denial | application-owned deny decision |

Every error path redacts secrets. Rejected outcomes carry stable reason codes,
never actionable judgment values.

## Evidence rules

- Live smoke evidence and offline security test evidence are recorded
  separately. No live smoke test exists in 0.2.0.
- CI needs no API keys. An optional live job must stay manual, isolated and
  explicitly approved.
- Hashes and fingerprints are identity, not signatures and not tamper-proof
  evidence.

## v0.4.0 status (Blood 0.0.30)

- BJ-017 remains **NOT PASSED / closed**. No live verification evidence exists
  and no permanent activation approval has been recorded. The budgeted live
  checks remain self-skipping without `BLOODJEV_API_KEY`; no live call was
  made in this iteration.
- Credential backend remains environment-only (`BLOODJEV_API_KEY`);
  persistent storage is blocked pending approval
  ([docs/bj4-002-credentials-decision.md](bj4-002-credentials-decision.md)).
- `auth status` is local-only and never prints values; `auth login` still
  fails closed before any prompt/stdin read; `auth verify` is gated.
- Studio browser server is blocked (no approved native listener capability);
  the terminal playground is the documented fallback
  ([docs/studio.md](studio.md)).
- Offline guarantees are unchanged: one request per logical evaluation, no
  retries/redirects/fallback, redacted headers, hashes not signatures.
