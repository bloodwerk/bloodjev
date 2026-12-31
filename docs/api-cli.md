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
bloodjev decide FILE|- --provider fake|fixture|typesafe --decision NAME [--state FILE] [--model ID] [--fixtures DIR]
bloodjev replay RECORD --contract FILE
bloodjev demo NAME --case CASE --provider fixture [--fixtures DIR]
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
- `demo`: the showcase surface; output is human-oriented deterministic reports.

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
