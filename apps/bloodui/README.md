# BloodUI: typed adaptive interfaces

Maps free-text requests to constrained, typed UI components (travel,
equipment, leave forms) with deterministic form state. Generated HTML is
inert output: labels are escaped, nothing is executed, and the demo never
processes interactions.

## Real input

One JSON document via `--input FILE` or `--context JSON`
(`apps/bloodui/sample-request.json`):

- `request` (string, required, max 65536 bytes): the user's request text.
- `fields` (object, required): the typed form fields (for example
  `destination`, `date`, `cabin` for travel; `start`, `end`, `reason` for
  leave; `category`, `justification` for equipment).

## Commands

```text
# offline: exact-match fixture execution (sample fixtures included)
bloodjev demo run bloodui --case custom --provider fixture \
  --fixtures tests/fixtures/demos/bloodui --input apps/bloodui/sample-request.json

# canned fixture cases
bloodjev demo run bloodui --case travel --provider fixture

# live: explicit live selection only; blocked while the transport gate is closed
bloodjev demo run bloodui --case custom --provider typesafe --input apps/bloodui/sample-request.json
```

## Expected output shape

A report with the request text, the intent/clarify judgments, the selected
interface (`TravelForm`, `EquipmentForm`, `LeaveForm` or a review notice) and
the deterministic form state (`draft` or `submitted`; submit attempts on a
draft are refused). Exactly one request per run.

## Input limits and errors

Document up to 65536 bytes; missing fields fail with typed codes
(`input.missing_request`, `input.missing_fields`); malformed documents fail
with `input.malformed_json`. Invalid field transitions fail closed.

## Privacy and cost

Live runs send the request text and fields to the provider: one request per
run. Field values may contain personal data; they are rendered escaped and
never stored. Provider pricing is external to BloodJev; no cost claims are
made. Generated markup is browser-only presentation and is never executed.
