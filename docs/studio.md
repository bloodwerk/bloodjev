# BloodJev Studio

Status: **blocked (native browser server); documented terminal fallback
available and tested.** No unapproved runtime dependency or FFI capability was
added.

## Native HTTP probe

1. The first-party `http` package offers an HTTP/1.1 server, but
   `blood pkg add http --dry-run` is refused because the package's transitive
   `tls` dependency would shadow the vendored workspace member
   `vendor/tls/package.blood`. It also requires `Process` and `Scheduler`
   capabilities not currently granted by BloodJev.
2. `std.sys.Net` exposes `recv`, `sendfile`, `accept_nonblocking_borrowed`,
   `close_quiet` and descriptor helpers, but no listener bind/listen API.
   Creating a loopback listener would require `std.os.Libc`/native FFI, which
   is not approved.
3. Serving browser assets safely also needs session-token, Host/Origin, CSRF
   and CSP enforcement on a request parser. A minimal hand-rolled server over
   an unapproved socket capability would not satisfy the brief's security
   contract.

Per the brief, Studio is therefore not claimed complete. `bloodjev studio`
reports the blocker with exit code 2 and points to the terminal fallback.

## Terminal fallback

`bloodjev playground --provider script --input responses.jsonl` is the
supported local fallback. It provides:

- **Overview/status**: `:show` and `:status` display provider/provenance,
  decision kind, model, input presence, upload consent, gate state,
  credential source presence (never a value), request budget and session call
  count.
- **Decision Lab**: Noul/Choice/Score/Box inputs, explicit `:execute`, typed
  validated results, policy disposition, latency and request count.
- **Contract Lab (offline part)**: `:validate` validates the current contract
  offline and prints its fingerprint with zero requests; `:export contract`
  writes the nonsecret TOML explicitly.
- **Vision**: local image path, bounded size/format validation, explicit
  `:confirm-upload yes` before any live box call, and SVG/coordinate output in
  reports and apps.
- **Sentinel Arena**: BloodSentinel app cases for benign, quoted and
  adversarial text with deterministic rule comparison.
- **Adaptive UI**: BloodUI app cases render allowlisted typed forms with
  escaped labels and deterministic state.
- **Showcase gallery**: `bloodjev showcase` enumerates all eight apps offline
  with fixture provenance and zero provider calls.
- **Evidence**: `:export evidence` emits sanitized metadata only on explicit
  request; `bloodjev replay` and BloodReplay perform zero-call replay with
  policy comparison.

Everything stays local: no live call happens on page/typing/model/sample
selection, no upload without consent, and no secret appears in prompts,
outputs, URLs or exports.

## Acceptance evidence available

- Offline startup/smoke: `bloodjev showcase` and scripted playground tests.
- Hostile/malformed inputs: existing BloodUI escaping and playground validation
  tests.
- Zero-call guarantees: playground `:status`/`:validate`, cancellation and
  upload-consent tests; showcase `provider_calls: 0`.
- Blocked: browser routes, browser session token/CSRF/CSP, screenshots and a
  live browser UI. These remain deferred until an approved native server
  capability exists or the maintainer explicitly approves a runtime
  dependency.
