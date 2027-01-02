# Final agent handoff (BJ3-013)

Status of the BloodJev 0.3.0 brief implementation at handoff. Every claim
below maps to recorded evidence (`taskledger` task `bloodjev-v030`, checks
check-0001..check-0201, changes change-0001..change-0096) or to a named
blocked item.

## Delivered (BJ3-001..BJ3-013)

| Item | State | Where |
|---|---|---|
| BJ3-001 baseline and probes | done | [docs/bj3-001-baseline.md](bj3-001-baseline.md) |
| BJ3-002 layout and module split | done | `src/`, `cli/`, `apps/`, `tests/fixtures/` |
| BJ3-003 profiles and config | done, offline verified | [docs/profiles.md](profiles.md) |
| BJ3-004 credentials | done, offline verified | [docs/credentials.md](credentials.md) |
| BJ3-005 transport review + bounded build | done; live checks maintainer-deferred | [docs/transport-backend-adr.md](transport-backend-adr.md), [docs/activation-plan.md](activation-plan.md) |
| BJ3-006 SDK facade | done, offline verified | `src/client.blood`, [examples/](../examples/) |
| BJ3-007 CLI surface | done, offline verified | [docs/api-cli.md](api-cli.md) |
| BJ3-008 examples and apps | done, offline verified | `examples/`, `apps/` |
| BJ3-009 playground | done, offline verified | [docs/playground.md](playground.md) |
| BJ3-010 evidence hardening | done, offline verified | [docs/evidence-recording.md](evidence-recording.md) |
| BJ3-011 packaging verification | done; registry blocked | [docs/package-installation.md](package-installation.md) |
| BJ3-012 CI and security lanes | done | [docs/testing-and-ci.md](testing-and-ci.md) |
| BJ3-013 documentation and release | this document | README + guides + release notes |

## Final verification (five commands, check-0197..check-0201)

| Command | Result |
|---|---|
| `blood check` | ok |
| `blood test --show-output` | 240/240 |
| `blood test --engine native --show-output` | 240/240 |
| `blood lint` | exit 0 (vendored upstream advice only) |
| `blood build bloodjev.main -o ./target/bloodjev` | ok |

All README quickstart commands were executed against the built binary before
this handoff (provider-info, demo list/run, decide --record, models list, ask,
playground, demo custom, exit codes).

## Blocked and deferred (what remains)

1. **Live checks (todo-0014, maintainer-deferred by explicit decision).**
   The approved budgeted checks are implemented and self-skipping
   (`src/transport/live_checks.blood`; phase 1: 2 calls, phase 2: 5 calls,
   consumer: 1 call). To run them: set `BLOODJEV_API_KEY` and execute the two
   `live check:` tests plus the consumer binary. Their redacted evidence
   lands in `artifacts/live-checks/evidence.jsonl`. The product gate constant
   stays closed until then.
2. **Permanent gate activation / production claims.** Tracked by `task-0003`
   (`typesafe-live-security`); requires the live evidence above plus the
   security review. No production support is claimed.
3. **Registry publication.** Blocked: the pinned Blood toolchain exposes no
   publish command (`docs/package-installation.md`). Release criterion
   "installable from the registry" is blocked, not met.
4. **Platform expansion.** Linux x86_64 only; other platforms are untested.

## Decisions on record

- Backend Option B (AWS-LC) approved for verification use (q-0001); not a
  production trust claim.
- Budgeted live checks approved in two phases (q-0002); execution deferred to
  the maintainer.
- Manifest version reconciled to the documented line and set to 0.3.0 at
  release; registry installability explicitly not claimed.

## Reading order for the next maintainer

1. [README.md](../README.md) (journeys and status vocabulary),
2. [docs/security-model.md](security-model.md) (gate state and rules),
3. [docs/activation-plan.md](activation-plan.md) (exactly what the live
   checks will do when run),
4. [docs/testing-and-ci.md](testing-and-ci.md) (how to re-verify everything).
