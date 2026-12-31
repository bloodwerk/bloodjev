# BloodRouter: exhaustive semantic dispatch

Typed support routing with confidence thresholds. One bundle request
classifies the ticket and flags ambiguity; dispatch goes only to the typed,
allowlisted handler and is always a dry run (the handler is named, never
invoked).

## Real input

One JSON document via `--input FILE` or `--context JSON`; the document is a
JSON string with the ticket text (`apps/bloodrouter/sample-ticket.json`).

## Commands

```text
# offline: exact-match fixture execution (sample fixtures included)
bloodjev demo run bloodrouter --case custom --provider fixture \
  --fixtures tests/fixtures/demos/bloodrouter --input apps/bloodrouter/sample-ticket.json

# canned fixture cases
bloodjev demo run bloodrouter --case billing --provider fixture

# live: explicit live selection only; blocked while the transport gate is closed
bloodjev demo run bloodrouter --case custom --provider typesafe --input apps/bloodrouter/sample-ticket.json
```

## Expected output shape

A report with the request text, the category/ambiguity judgments, the
`route to <category>` decision and `handler invoked: <category> (exactly once)`.
Only the four typed categories can be dispatched: billing, engineering,
operations, general. Unknown or low-confidence labels route to review and
invoke no handler.

## Input limits and errors

The ticket document is limited to 65536 bytes and must be a JSON string;
empty or malformed documents fail with typed codes (`input.not_a_string`,
`input.empty_ticket`, `input.malformed_json`). Evaluation failures fail closed
and invoke no handler.

## Privacy and cost

Live runs send the ticket text to the provider: one request per run. Ticket
text may contain personal data; it is not stored. Provider pricing is
external to BloodJev; no cost claims are made. Dispatch is always dry-run:
no message or ticket is ever sent anywhere.
