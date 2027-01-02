# API and CLI reference

## Library API

Everything `pub` in the `bloodjev` package is the library surface (see
`lib.blood`). Highlights:

| Area | Entry points |
|---|---|
| Compile | `compile_contract`, `parse_contract`, `decision_fingerprint` |
| Evaluate | `build_request`, `evaluate_wire`, `fixture_evaluate`, `apply_policy`, `evaluate_bundle_policy` |
| Validate | `validate_state`, `resolve_state`, `load_state_schema`, `check_state_schema`, `project_state` |
| Replay | `write_record`, `parse_record`, `read_records`, `append_record`, `replay_exact`, `reevaluate_policy` |
| Capabilities | `decode_models_response`, `classify_api_status`, `model_selection_matches` |
| Transport | `TransportEndpoint`, `TransportRequest`, `scripted_send`, `transport_send`, `typesafe_models_request` |
| Images | `inspect_image`, `pixel_rect`, `render_overlay_svg`, `load_image_asset` |

Consumption from a separate example package is not yet possible (Blood package
tooling installs published dependencies and BloodJev is not published). The demo
modules are the verified in-repo consumers.

## CLI

```text
bloodjev validate FILE|-
bloodjev compile FILE|-
bloodjev provider-info
bloodjev decide FILE|- --provider fake|fixture|typesafe --decision NAME [--state FILE] [--model ID] [--fixtures DIR] [--record FILE]
bloodjev replay RECORD --contract FILE
bloodjev demo NAME --case CASE --provider fixture|typesafe [--fixtures DIR]
bloodjev demo run NAME --case CASE --provider fixture|typesafe [--fixtures DIR] [--input FILE | --context JSON] [--model ID]
bloodjev demo list
bloodjev models list [--profile NAME]
bloodjev ask --question TEXT [--context TEXT | --input FILE | --stdin] [--model ID] [--provider fake|typesafe] [--profile NAME]
bloodjev classify --question TEXT --choices a,b,c | --choice a --choice b [...same input flags]
bloodjev score --question TEXT [...same input flags]
bloodjev locate --question TEXT --image FILE [...same input flags]
bloodjev playground --provider script|typesafe [--input FILE] [--profile NAME] [--model ID]
bloodjev init [DIR]
bloodjev auth login [--profile NAME] [--stdin]
bloodjev auth status|test|verify|logout [--profile NAME]
bloodjev showcase [--provider fixture] [--budget N --consent] [--fixtures DIR] [--model ID]
bloodjev studio
bloodjev config show | config path
bloodjev profile list|create NAME|use NAME|remove NAME
bloodjev doctor [--live]
bloodjev help
```

- `FILE|-`: `-` reads stdin. Contract and state cannot both read stdin
  (ambiguous input is refused with exit 2); the same rule applies to replay's
  record and contract arguments.
- `decide --provider fake`: legacy deterministic single-decision path, behavior
  unchanged from 0.1.0.
- `decide --provider fixture`: full pipeline (state validation, projection, one
  fixture request, normalization, policy) with provenance in the JSON output.
  `--fixtures DIR` selects the fixture root (default `tests/fixtures/system_one`).
- `decide --provider typesafe`: the complete live path; blocked by the security
  gate with exit 2 and a precise reason, zero network calls.
- `replay`: verifies each record's contract fingerprint against the compiled
  contract, then replays offline. Mismatches exit 2.
- `decide --record FILE`: explicit opt-in evidence recording; one JSONL record
  per run (judgment values and identities, never raw state or credentials) plus
  one safe log line on stderr. See [docs/evidence-recording.md](evidence-recording.md).
- `demo`: the showcase surface; canned `--case CASE` runs are fixture-backed,
  `--case custom` takes real input as one JSON document via `--input FILE` or
  `--context JSON` (each app README documents its schema and sample). Output is
  human-oriented deterministic reports.
- `models list`: deterministic offline catalog with zero provider calls; live
  discovery would be one explicit `GET /v1/models` and is gate-blocked.
- `playground`: terminal session with explicit `:execute` only, upload consent
  for live images, request budget display and sanitized explicit exports. See
  [docs/playground.md](playground.md).
- `showcase`: default-offline runner for all eight demo apps emitting a JSON
  summary with zero provider calls. Live batch mode requires explicit
  `--budget N --consent` and stops while the gate is closed.
- `studio`: reports the documented Studio blocker (see
  [docs/studio.md](studio.md)); use `playground` as the terminal fallback.
- `auth status` reports source/backend/presence/gate locally without secrets;
  `auth verify` is an alias of `auth test` and remains blocked today.
- `doctor` reports platform, config path, selected profile, credential
  source/presence, gate, provider readiness and remediation without network
  unless `--live` is explicitly passed (which is blocked).

### Exit codes (unchanged from 0.1.0)

| Code | Meaning |
|---|---|
| 0 | accepted / success |
| 1 | I/O or execution failure (including fixture miss and malformed responses) |
| 2 | usage, contract, capability or identity error |
| 3 | policy rejection |

### Machine output

- Exactly one JSON object on stdout per machine command; diagnostics on stderr;
  no ANSI escapes in JSON.
- Accepted output: `{"decision","provider","provenance","provider_calls","status","result"}`.
- Rejected output: `{"decision","provider","provenance","provider_calls","status","rejected","reason"}`;
  reason codes are stable (`probability_below_minimum`, `confidence_below_minimum`,
  `missing_confidence`, `probability_above_maximum`) and carry no judgment values.
- Bundle output: `results` map on acceptance; `reason: "atomic_policy_rejection"`
  plus per-child diagnostics (names and reasons only) on rejection.
- `provider-info` reports per-provider status: `fake` and `fixture` implemented
  and offline, `typesafe` blocked with protocol `system-one-0.2.0` and
  `live_verified: false`.
- Replay output: `{"count","outcomes":[{record_id,status,reason,error_code}],"status":"replayed"}`.
