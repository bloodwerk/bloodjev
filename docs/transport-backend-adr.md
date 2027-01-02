# Live HTTPS transport backend ADR (BJ3-005)

Status: **backend B (AWS-LC-backed Blood TLS) approved for the bounded transport
build on 2026-12-31** (maintainer decision recorded as `q-0001` on task-0003).
Activation of the live `typesafe` adapter remains separately gated and is NOT
approved; `TypesafeTransport.security_gate_passed` stays false for both gate
values so it is never a user-controlled bypass. Review date 2026-12-31 on Blood
0.0.28. Security gate owner: taskledger `typesafe-live-security` (task-0003).

## Decision required

The brief directs evaluating three backends and recommends investigating C first
for practical HTTPS support, explicitly not as approval. On 2026-12-31 the
maintainer approved option B, AWS-LC-backed Blood TLS (`tls.awslc`), for the
bounded transport build. That approval covers the FFI capability the backend
requires (`allow_ffi` on the dependency edge; BloodJev itself declares no C
sources and no `ffi` capability). It does not approve live activation, spending
or publication; the live adapter ships blocked and performs zero network calls.

## Option A: hardened native Blood TLS

Catalog `tls` / `tls.io`: "TLS 1.3 and certificate checks; only `tls.io` uses
sockets (unaudited; not for production)". `http.tls` repeats "unaudited; not for
production" and additionally requires Clock, Fs, Net, Process, Random, Scheduler
capabilities.

Disposition: cannot satisfy the gate as shipped. The packages explicitly declare
themselves unaudited and not for production; the gate does not accept test passes
on an unaudited stack as security readiness. Revisit only with an audited release
or an explicit authority decision documented in task-0003.

## Option B: AWS-LC-backed Blood TLS

Catalog `tls.awslc` (early): "AWS-LC `tls.Tls`", capabilities Fs, Random, ffi.
Status is early. A dry run requires an FFI capability grant and transitive
`allow_ffi` on every dependency in the path.
Disposition: **approved 2026-12-31 and implemented behind the closed gate**.
Outstanding items from the review are resolved as follows: the vendored manifest
pins `anomalyco/awslc` `v5.19.0-1` archives by SHA-256 for eight targets
(version/patch policy recorded in docs/tls-vendor-provenance.md); the FFI surface
is the shim's fixed 18 `blood_tls_*` symbols with per-connection `SSL_CTX`
teardown and mutex-guarded handle generations; trust stores are explicit per
connection with no default verify paths; TLS 1.3 only with session tickets off.
AWS-LC itself is not claimed to be audited by BloodJev; the vendored `tls`
sources carry upstream's "early pre-alpha and unaudited" notice, and the AWS-LC
archives are the pinned backend the maintainer approved.

## Option C: narrow libcurl FFI (recommended first investigation)

Host facts (verified 2026-12-31): libcurl 8.23.0 (release 2026-10-14), SSL
backend OpenSSL 3.6.5, features include AsynchDNS, alt-svc, HSTS, brotli, zstd,
nghttp2/ngtcp2/nghttp3, GSS-API, libssh2, libidn2, libpsl. Transitive runtime
references observed: OpenSSL 3.6.5, glibc, nghttp2, ngtcp2, nghttp3, libidn2,
libpsl, libssh2, krb5, zstd (plus brotli). The host installation is not a
distributable dependency: its library output carries no license files and consumer
machines are not covered by its presence.

Blood 0.0.28 FFI surface (from `blood guide ffi`, verified): `extern service`
imports; `std.ffi.CStr` for NUL-terminated strings; `std.ffi.Ptr`/`MutPtr` and
transparent handle structs for C pointers; typed variadic declarations with `...`
(as proven by `std.os.Libc.open`/`fcntl`, including shape-split bindings
`fcntl`/`fcntl_ptr`); `@indirect` for calling C function pointers; `@export` for
C-callable entry points; `Ffi.Link` (`c_sources`, `libs`, `lib_dirs`, `ld_flags`)
and SHA-256-pinned `Ffi.archives`; `allow_callbacks` marks callback symbols;
buffers are freed after last use, with `defer keep(v)` to pin memory C retains.
Native targets only: wasm32 has no libcurl and must fail closed.

Assessment of required semantics against that surface:

| Concern | Finding |
|---|---|
| FFI ABI | `curl_easy_setopt`/`curl_easy_getinfo` are C variadic. Typed `...` bindings are plausible in the style of `std.os.Libc`, shape-split per option (long vs pointer vs callback), but must be verified against the exact libcurl headers and Darwin arm64 variadic stack rules before any binding lands. |
| Callbacks | libcurl expects C function pointers (write, header, progress) plus `void *userp`. Passing `@export`ed Blood functions as C callbacks and routing `userp` through a `std.hot` storable box is the expected shape; the exact address-of-export mechanism and lifetime pinning need explicit verification. FFI callbacks must not outlive buffers. |
| Memory ownership | Per-option copy semantics differ (`CURLOPT_POSTFIELDS` retains caller memory, `CURLOPT_COPYPOSTFIELDS` copies, URL handling changed across versions). Each retained buffer needs `keep` pinning until `curl_easy_cleanup`; `curl_slist` chains and headers are freed on every path. No claims until verified against 8.23.0 headers. |
| VM / native | Native only. wasm32 and any target without libcurl must return a typed `TlsUnavailable`-style failure without constructing sockets. |
| Linking | System `libs: ["curl"]` is a host dependency, not distribution. `Ffi.archives` vendoring brings the whole transitive tree (OpenSSL + HTTP/2/3 + SSH + IDN + Kerberos...) and needs SHA-256 pins, rpath/linker review and a supported-platform matrix. |
| Dependency distribution | Not solved. Vendored archives require a patch/refresh policy; system linking leaves trust-store and version behavior to each host. Both need maintainer decision. |
| Licensing | curl/libcurl: permissive MIT/X-style "Copyright and Permission Notice" (curl.se/docs/copyright.html; github.com/curl/curl COPYING). OpenSSL 3.0+: Apache License 2.0 (openssl.org/source/license.html). Exact license files must be preserved and checked against every vendored source at investigation time; the host Nix outputs stripped them. |

Disposition: **recommended first investigation**, per the brief, but no shim or
binding may be added without explicit approval. If the investigation concludes a
small C shim is unavoidable (for example to normalize variadic setopt), the shim
stays transport-only and needs its own explicit approval. No external curl or
Python process in production. No unaudited custom cryptography.

## Requirements any approved backend must keep (section 7)

- Stable `TransportRequest`/`TransportOutcome` boundary; pure construction never
  holds credentials; injection only at the send boundary using the documented
  `Authorization: Bearer <API_KEY>` scheme from the pinned OpenAPI spec.
- HTTPS only; normalized `https://api.typesafe.ai` allowlist; hostname
  verification, trusted chain, expiry, SNI and minimum TLS policy per backend; no
  insecure flag, no HTTP downgrade.
- No redirects (including same-origin), no implicit proxy behavior, no retries,
  no provider fallback, no hidden discovery.
- Bounded connect/total timeout, request and response bytes, header size/count
  and decompressed size; limits enforced before allocation; 1 MiB request cap
  preserved.
- Typed failures for TLS verification, timeout, cancellation, DNS/I/O, oversized
  response, invalid endpoint, unavailable backend; API classification preserved
  for 401/403, 429, 5xx, other 4xx, malformed response; no raw remote error
  bodies in diagnostics.
- Diagnostic capture allowlists status, latency and safe request IDs only; header
  redaction remains denylist plus allowlist.
- Verification matrix against a controlled local HTTPS server with an isolated
  test CA and dummy keys (valid chain/host, wrong host, expired cert, untrusted
  root, incomplete chain, SNI, plain HTTP, redirects, malformed headers,
  oversized/chunked/compressed bodies, slow connect/read, cancellation,
  connection reset, 401/403/429/500, malformed JSON, concurrency, canary
  redaction, zero network on offline/preflight rejection) before any activation.

## Verification matrix (section 7): run 2026-12-31, all passing

`src/transport/https_tests.blood` runs the isolated matrix against a local
HTTPS test server (pure-Blood `tls.TlsServer` over `std.sys.Net`, ed25519 test
PKI built in-test; dummy keys only) on both Blood test engines, alongside the
full suite (165/165 each):

| Brief item | Case |
|---|---|
| valid chain/host | `valid chain and hostname complete one bounded exchange` |
| wrong host | `wrong host certificate is rejected` (`certificate-host-mismatch`) |
| expired cert | `expired certificate is rejected` (`certificate-expired`) |
| untrusted root | `untrusted root is rejected` (`certificate-rejected`, the stable AWS-LC class for this path) |
| incomplete chain | `incomplete chain is rejected` (`certificate-unknown-issuer`) |
| SNI | `SNI selects the named identity`; `IP literal origins send no SNI` |
| plain HTTP | `plain HTTP peers fail typed` |
| redirects same/different origin | `same origin redirects are returned unfollowed`, `cross origin redirects are returned unfollowed` (exactly one request, no second connection) |
| malformed headers | `malformed response headers fail typed` |
| oversized/chunked/compressed body | `oversized response bodies are refused before buffering`, `chunked bodies decode within bounds and reject oversize`, `compressed responses are refused` (no Accept-Encoding is offered) |
| slow connect/read | `slow connects trip the connect deadline`, `slow responses trip the request deadline` (bounded `Timeout`) |
| cancellation | `cancellation aborts promptly and is typed` (`Cancelled`) |
| connection reset | `abrupt truncation mid body fails typed` (`Io`, truncation is never success) |
| 401/403/429/500 | `API status classes reach the caller unmodified` |
| malformed JSON | `malformed JSON bodies arrive intact for upper layer classification` |
| concurrent requests | `concurrent exchanges each perform exactly one request` |
| canary redaction | `request offers no Accept-Encoding and the canary stays on the wire only` (the synthetic canary appears only in the captured `Authorization` header on the allowlisted wire, never in outcomes) |
| zero network on rejection | `allowlist and request rejections perform zero network work` |

Test endpoint override: there is none to disable. The engine's origin check is
an exact match against one caller-supplied allowlist entry, profile
configuration pins `base_url` to `https://api.typesafe.ai`, and the future live
wiring passes exactly that origin. Local test origins exist only inside test
bodies with synthetic canary credentials.

ABI and cleanup evidence: the vendored shim links exactly its 18 declared
`blood_tls_*` symbols (link-time verified), sockets are closed and TLS handles
released on every exit path (the matrix's failure cases exercise the abort and
close paths and every test joins its server thread), and no callback bridge is
used (the shim is memory-BIO sans-I/O).

## Gate state

Activation: NOT approved. The bounded transport (`src/transport/https.blood`) is
built and matrix-verified, and the AWS-LC backend compiles and links from the
vendored workspace members, but the live `typesafe` adapter remains unavailable
for both `security_gate_passed` values (`typesafe_send` fails closed; tests
assert zero network calls and no credential reads). Live verification with a
maintainer key and real authenticated smoke stays BLOCKED until a separate
activation approval lands in task-0003; production readiness is not advertised.

## v0.4.0 audit on Blood 0.0.30

- Toolchain moved from 0.0.28 to 0.0.30; vendored `tls` / `tls.awslc`
  provenance and pinned AWS-LC archives are unchanged.
- Origin allowlist remains exactly `https://api.typesafe.ai`; credentials are
  injected only at the send boundary, never forwarded to another origin.
- The local TLS matrix remains passing: valid chain/host, wrong host, expired,
  untrusted root, incomplete chain, SNI/no-SNI IP literal, plain HTTP,
  same/cross-origin unfollowed redirects, malformed headers,
  oversized/chunked/compressed bodies, connect/request deadlines,
  cancellation, abrupt truncation, status classes, malformed JSON, concurrent
  exchanges, canary redaction and zero network on rejection.
- Residual risks unchanged: same-user local process trust, unaudited early
  AWS-LC/vendor status, no guarantee against future upstream API drift until a
  separately approved live check runs, and no production support claim.
