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

## BJ-017 live transport gate: NOT PASSED (0.2.0)

The brief's hard gate: "unaudited transport is not production-ready merely
because tests pass. Do not enable live provider by default or advertise
production support without documented security readiness and explicit authority
approval."

Evidence gathered 2026-12-30 (`taskledger check-0011`, `blood pkg search`):

| Package | Declared status |
|---|---|
| `tls`, `tls.io` | "TLS 1.3 and certificate checks; only `tls.io` uses sockets (unaudited; not for production)" |
| `http.tls` | "HTTPS for `http` clients (unaudited; not for production)" |
| `tls.awslc` | early; AWS-LC `tls.Tls` via `ffi` |
| x509 test-root tooling | no first-party packages match `x509` |

Decision: the live `typesafe` adapter ships **unavailable**. `typesafe_send`
returns `TransportFailure.TlsUnavailable` with a precise reason and performs
zero network calls. It never reads credentials. `provider-info` reports the
live provider as blocked with the same reason. The pure codec, fixture provider
and all demos ship fully functional offline.

The transport probe required by BJ-017 (controlled local test server, test
trust roots, chain/hostname/SNI/expiry/redirect/cancellation matrix) is
deferred with the hardening task below: running it against a stack that
declares itself unaudited cannot pass the gate, and a foreign-runtime bridge is
forbidden. The probe becomes the first deliverable of the hardening task once
an audited TLS stack or an approved authority decision exists.

Tracked remediation: taskledger task `typesafe-live-security` ("Live TypeSafe
HTTPS adapter security hardening (blocked in 0.2.0)"). It owns: audited TLS
selection or explicit authority approval, the full probe matrix, credential
handling verification, a manual isolated live smoke test with valid credentials,
a known model, bounded request and cost, synthetic state, and no automatic CI
execution.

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
