# Live transport activation plan (BJ3-005)

Status: AWAITING EXPLICIT MAINTAINER APPROVAL. Nothing in this document has
been executed. The BJ-017 transport gate (`security_gate_passed`) stays
false, and every live check below is blocked until the maintainer records
approval in `task-0003`. This plan exists so the approval decision can name
exactly what it authorizes.

## What approval authorizes

1. **Activation**: set the BJ-017 gate for the verified AWS-LC-backed
   transport build only (docs/transport-backend-adr.md Option B, reviewed
   under `typesafe-live-security`). Activation is a code-level constant
   release action, never a user-controlled flag or bypass.
2. **Budgeted live checks** against `https://api.typesafe.ai` with the
   maintainer-supplied API key, in two separately authorized phases:

   **Phase 1 (2 provider calls):**
   - redacted model discovery (`GET /v1/models`), recorded without headers;
   - one single decision (noul) with bounded synthetic input.

   **Phase 2 (6 provider calls, separately authorized after reviewing
   phase 1):**
   - the four supported primitives (noul, choice, score, box) with bounded
     synthetic inputs;
   - one bundle decision;
   - one external consumer facade check (`bloodjev-consumer`).

   Total proposed maximum: 8 calls (phase 1 = 2, phase 2 = 6). Attempted
   requests, including failures, count; no automatic retries.
3. **Evidence**: every check records redacted evidence per
   `docs/evidence-recording.md` (no auth headers, no raw credentials; request
   and response metadata with bounded bodies where explicitly opted in).
   Actual provider responses are recorded as live evidence, never as fixture
   values.

## What approval does not authorize

- No production traffic, no spending beyond the stated call counts, no
  automated or scheduled live jobs, no live calls in PR or fork CI, and no
  publication.
- No change to offline behavior, golden fixtures or legacy compatibility.
- The gate stays closed again after the checks; the recorded evidence is the
  deliverable, not a permanent activation.

## Rollback

Activation is reverted by re-closing the gate constant (the default state);
live checks are one-shot and bounded by the call counts above.

## Execution checklist (post-approval)

1. Record the approval reference from `task-0003` in the change log.
2. Enable the gate in the verified build; rebuild; run the full offline
   suite to prove nothing else changed.
3. Phase 1 checks; record redacted evidence; report results before asking for
   phase 2.
4. Phase 2 checks after separate authorization; include the consumer check.
5. Re-close the gate; run the full suite again; record counts.

## v0.4.0 budget reconciliation

The BJ4 brief resolves the earlier ambiguity: phase 1 proposes 2 calls and
phase 2 proposes 6 calls (four primitives, one bundle, one external consumer
facade check), for a maximum of 8 attempted calls. Attempted requests
including failures count; stop on unexpected errors/security issues/exhausted
budget. Phase 2 still requires separate approval after phase 1 evidence.
Permanent activation remains a separate security decision. Status at this
iteration: no approval, key or live evidence supplied; 0 calls made; gate
closed.
