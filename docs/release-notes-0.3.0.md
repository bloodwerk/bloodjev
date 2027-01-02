# BloodJev 0.3.0 release notes (proposed)

Status: **proposed source release**. Nothing is published or tagged without
authorization. Registry publication is blocked and the live transport gate is
closed; see the blocked list below. No production support, SLA or security
guarantee is claimed.

## What 0.3.0 delivers

- **Configuration and profiles** (BJ3-003): versioned profile schema with
  strict resolution, atomic operations and documented XDG locations and
  environment precedence.
- **Credentials** (BJ3-004): a redacted secret abstraction, an in-memory
  store with rotation and logout, a login lifecycle that refuses to read keys
  while the transport gate is closed, and repository exclusion rules that keep
  secrets, local config and recordings out of the tree.
- **Verified transport** (BJ3-005): the AWS-LC-backed bounded HTTPS client
  (pure-Blood TLS state machine, pinned SHA-256-verified native crypto,
  memory-BIO shim) wired behind the BJ-017 gate with single-origin,
  no-redirect, no-retry, bounded exchanges, deadlines and cancellation.
- **SDK** (BJ3-006): the `JevClient` facade with profiles, injected
  transports, explicit cached model discovery, typed primitives and
  contract/bundle evaluation; six runnable examples.
- **CLI** (BJ3-007): the complete documented command surface including the
  terminal playground, explicit opt-in evidence recording and the eight
  applications with real-input modes and samples.
- **Evidence** (BJ3-010): locked atomic appends, strict typed corruption
  handling, size and count bounds, and the documented recording/redaction
  policy.
- **Verification** (BJ3-011/012): external consumer package verified from an
  unrelated working directory, four-lane credential-free CI, deterministic
  secret scanning and release-artifact inspection.

## Verification summary

- 240/240 tests on the VM lane and 240/240 on the native engine.
- `blood lint` 0 findings outside the vendored upstream trees.
- Every README quickstart command executed against the built binary.
- Secret scan: 3 hits, all on the reviewed synthetic baseline (negative-
  tested). Artifact inspection: 410 entries, no secrets, config, recordings or
  build outputs.

## Blocked in 0.3.0

1. **Live TypeSafe verification**: the BJ-017 gate stays closed. The approved
   budgeted live checks (2 + 5 + 1 calls) are implemented in
   `src/transport/live_checks.blood`, self-skip without `BLOODJEV_API_KEY`,
   and are maintainer-deferred (q-0002). No live result is claimed.
2. **Registry publication/installation**: the pinned toolchain has no publish
   command. Verified local consumption is documented instead; installability
   from a registry is not claimed.
3. **Permanent product gate activation**: a security-review decision tracked
   by `task-0003` (`typesafe-live-security`), conditional on the recorded
   live evidence above.

## Remaining-risk register

| Risk | Status | Mitigation |
|---|---|---|
| Live behavior unverified | blocked, recorded | budgeted checks ready; gate closed; no claims |
| No audited TLS review of `tls`/`tls.awslc` | accepted for verification use only | ADR marks them early/unaudited; production use prohibited until review |
| Platform coverage (Linux x86_64 only) | documented | unsupported platforms named as unsupported |
| PyJev upstream suites unrun (no pytest) | documented | parity claimed only against pinned fixtures and goldens |
| Credential persistence | fail-closed by design | persistent stores refuse without verified ownership; env override is the documented source |
| Filesystem race resistance | documented limitation | path checks are not race-resistant against a hostile same-user process; writes are atomic but not fsync-durable |

## Upgrading from 0.2.0

- Legacy outputs (`decide --provider fake`, `replay`, canned `demo` cases) are
  byte-compatible; exit codes are unchanged.
- The manifest version line is reconciled (0.1.0 mismatch resolved); the
  version is set to 0.3.0 at this release.
- New commands and flags are additive; unknown combinations are refused with
  exit 2 rather than ignored.
- The facade's live-send path now carries explicit service requirements;
  consumers provide the documented layers at their root
  ([docs/package-installation.md](package-installation.md)).
