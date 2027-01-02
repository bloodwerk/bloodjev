# System One protocol conformance

Source-first inventory of the pinned upstream protocol and BloodJev 0.2.0 status.

## Pinned sources

| Source | Reference | Retrieved | Digest / SHA |
|---|---|---|---|
| TypeSafe OpenAPI schema | `https://api.typesafe.ai/openapi.json` (snapshot: `docs/spec/typesafe-openapi.json`) | 2026-12-30 | SHA-256 `9effe21f1d0faf71176670bed554232678652a0332784f136649619dc989d917`, `info.version: 0.2.0`, `openapi: 3.1.0` |
| TypeSafe System One docs | `https://docs.typesafe.ai/api/system-one` | 2026-12-30 | rendered from the same OpenAPI schema |
| TypeSafe List models docs | `https://docs.typesafe.ai/api/list-models` | 2026-12-30 | same schema |
| TypeSafe request rules | `https://docs.typesafe.ai/api/errors` | 2026-12-30 | see Limits |
| PyJev compatibility target | `https://github.com/ledgerwerk/pyjev` tag `v0.2.1`, commit `905ba2cc8f370fc4b917fc258e84d770ce3826b1` | 2026-12-30 | equals current upstream `main` at retrieval time; no newer release exists to compare |
| BloodJev baseline | `bloodwerk/bloodjev` commit `cb50f9d6a52979c13a8cd6685e08f042a478b37949298d2fa79b943f5b8b890c` (`main`) | 2026-12-30 | pre-change tree |

## Environment recorded at preflight

| Item | Value |
|---|---|
| Compiler | `blood 0.0.28 (#de7e0ab5, store vintage #b6a0044a)` |
| Platform | Linux x86_64 (WSL2 reported baseline) |
| Package lock | `package.lock` SHA-256 `526c04326db3661a2237b062bd7029e125d8927676556d9bd771b5221f26db51`, dep `toml` pinned to `refs/tags/v0.0.28` |
| Baseline checks | `blood check` ok; VM 38/38; native 38/38; `blood lint` 0 findings; `blood build -o target/bloodjev` ok (recorded as planning checks before edits) |

## Operations

| Operation | Method / path | Status | Notes |
|---|---|---|---|
| System One evaluation | `POST /v1/systemone` | implemented (codec BJ-012) | JSON body or multipart; multipart is tracked, not implemented (see Unsupported) |
| Model discovery | `GET /v1/models` | implemented (BJ-019) | `ModelMetadataList { models: [ModelMetadata{name, description, release_date}] }`, all required fields |

## Request envelope (`SystemOneRequest`)

| Field | Schema location | Required | Status | Notes |
|---|---|---|---|---|
| `model` | `SystemOneRequest.model` | no | implemented | May also be supplied as `?model=` query; when both, values must match exactly. No default substitution in BloodJev. |
| `state` | `SystemOneRequest.state` | yes | implemented | `string \| object \| array` (`x-accepts: string \| object \| array`) |
| `questions` | `SystemOneRequest.questions` | yes | implemented | map name -> `Question`, `minProperties: 1`; names are response keys |
| `assets` | `SystemOneRequest.assets` | no | implemented (inline base64 only) | map placeholder -> `Asset`; `minProperties: 1` when present; multipart `part` form not implemented |

## Question types

| Type | Fields | Limits / semantics | Status |
|---|---|---|---|
| `noul` | `type`, `instructions?`, `criteria? {true?, false?}` | probability of yes/true in [0,1] | implemented |
| `choice` | `type`, `instructions?`, `criteria` map | `minProperties: 1`, `maxProperties: 255`; a choice with no description is judged by name | implemented |
| `score` | `type`, `instructions?`, `criteria` array | `minItems: 1`, `maxItems: 10`; ordered levels, score starts at 0 | implemented |
| `box` | `type`, `instructions?` | requires header `TypeSafe-Danger-Zone-Images: true`; image asset required | implemented (BJ-018) |

`instructions` and `criteria` values accept `string | object | array` (structured content, `x-accepts`). BloodJev preserves these JSON values verbatim in encoding.

## Answer types

| Type | Fields | Semantics | Status |
|---|---|---|---|
| `noul` | `type`, `noul` | probability in [0,1]; near 0.5 = uncertainty | implemented |
| `choice` | `type`, `choice`, `confidence`, `probabilities` | `choice` must be one of the requested criteria keys; `probabilities` keys must equal criteria keys; confidence in [0,1]; probabilities sum approx. 1 | implemented |
| `score` | `type`, `score`, `confidence`, `legend`, `probabilities` | `score` is the probability-weighted expected level (may be fractional); `legend` keys `"0".."n"`; `probabilities` keyed like legend; confidence in [0,1] | implemented |
| `box` | `type`, `box`, `confidence` | `box: BoxCoordinates {top, bottom, left, right}`; normalized fractions of image height (top/bottom, measured from the top) and width (left/right, measured from the left), each expected value in [0,1]; `top <= bottom`, `left <= right`; `confidence` is `number \| null` | implemented |

Result mapping is by question name, never by position. Answer `type` must match its question `type`.

- Box cardinality: one box per question (pinned PyJev semantics); there is no explicit not-found outcome. When absence matters, ask a companion Noul question in the same request (documented no-detection behavior). Pixel mapping (floor, clamped) and self-contained SVG overlays live in `src/image.blood`; image byte and dimension bounds are enforced there at the asset-handling boundary.
## Response envelope (`SystemOneResponse`)

| Field | Required | Status | Notes |
|---|---|---|---|
| `model` | yes | implemented | resolved model name, may differ from requested alias |
| `answers` | yes | implemented | `minProperties: 1`; every requested question must be answered exactly once |
| `usage` | yes | implemented | `Usage { input_tokens, output_tokens }` both required integers |

Unknown extra response metadata: tolerated at the envelope level only (ignored but recorded in conformance tests); unknown answer primitives, missing results, duplicate names and malformed distributions fail closed.

## Error envelopes

| Status | Schema | Status | Notes |
|---|---|---|---|
| `400` | `HTTPBadRequestError { detail: string \| object }` | implemented | decoded as typed `http_400` |
| `422` | `HTTPValidationError { detail: [ValidationError{loc, msg, type, input?, ctx?}] }` | implemented | `loc`, `msg`, `type` required per item; decoded as typed `http_422` |
| other 4xx/5xx | (unspecified bodies) | implemented | typed `http_status` with bounded body capture |

Authentication: `Authorization: Bearer <API_KEY>` (`HTTPBearer`). Credentials are injected only at the live boundary; they never enter contract identity, fingerprints, pure encoding or recordings.

## Assets

| Field | Status | Notes |
|---|---|---|
| `Asset.type` | implemented | const `image` |
| `Asset.format` | implemented | enum `png`, `jpg`, `jpeg`; actual format detected from bytes upstream |
| `Asset.data_base64` | implemented | inline base64; bounded decode |
| `Asset.part` | tracked, not implemented | multipart request bodies are out of scope for 0.2.0; a `part` asset is rejected explicitly |

Image requests must set header `TypeSafe-Danger-Zone-Images: true`. Long context requires `TypeSafe-Danger-Zone-Long-Context: true` (forwarded verbatim when configured).

## Limits (from `https://docs.typesafe.ai/api/errors`, 2026-12-30)

Payload and numeric bounds enforced locally before allocation (fail closed):

| Limit | BloodJev bound | Source |
|---|---|---|
| Request body (JSON) | 1 MiB | local bounded transport (upstream documents bounded bodies; exact byte limit not published) |
| Response body | 1 MiB | local bounded transport |
| Base64 asset payload | 4 MiB decoded | local bound |
| Questions per request | 255 | local bound; upstream documents Choice max 255 criteria and Score max 10 levels |
| Choice criteria | 1..255 | schema `minProperties`/`maxProperties` |
| Score criteria | 1..10 | schema `minItems`/`maxItems` |
| JSON depth | 32 | local bound |
| Non-finite numbers | rejected | JSON forbids; explicit check before encoding |

Where upstream documents no exact numeric bound, the local bound is recorded as conservative and named in code.

## Normalization semantics (BloodJev, pinned PyJev v0.2.1)

- State contracts follow PyJev `state_schema` + `state_include` semantics (`pyjev/state.py`, `pyjev/paths.py` at the pinned commit).
- `state_include` projection uses dotted key / bracket index paths (`items[2].id`); conflicting or sparse-array paths are rejected; a missing included path is an error; excluded fields never enter the request.
- JSON Schema subset: BloodJev validates state with a documented bounded subset of Draft 2020-12 (`type`, `required`, `properties`, `additionalProperties`, `items`, `minItems`, `maxItems`, `minLength`, `maxLength`, `enum`, `const`, `minimum`, `maximum`, `exclusiveMinimum`, `exclusiveMaximum`, `minProperties`, `maxProperties`, and boolean schemas). The `pattern` keyword is rejected because Blood has no audited regex engine. Any other keyword is rejected explicitly, never silently ignored. Remote `$ref` is rejected; local `$ref` resolution is not supported in 0.2.0.
- Missing versus null: projection distinguishes a missing key (error for included paths) from an explicit JSON `null` (valid value if the schema allows it).
- Canonical request identity and canonical state identity are computed separately from the contract fingerprint (see `docs/architecture.md`).

## Unsupported / tracked items

| Item | Status | Reason / remediation |
|---|---|---|
| Multipart request body (`request` + image parts) | not implemented (explicit rejection) | Inline `data_base64` covers documented use; multipart requires a native MIME encoder. Tracked as upstream-derived follow-up. |
| `Asset.part` | not implemented (explicit rejection) | Depends on multipart. |
| Remote `$ref` in state schemas | rejected by design | Security rule: no remote fetching. |
| JSON Schema keywords outside the bounded subset | rejected explicitly | Blood has no audited JSON Schema package; subset is documented above. |
| Regional endpoints | not implemented | Single documented origin `https://api.typesafe.ai` pinned by default. |

## Fingerprint compatibility

0.2.0 adds wire DTOs, bundles and Box on top of the 0.1.0 contract model. Existing contract fingerprint inputs are unchanged; documented golden fingerprint fixtures are preserved. Bundle fingerprints use a documented additive v2 identity string, they do not alter 0.1.0 hashes (see `docs/architecture.md`).

## Live readiness

See `docs/security-model.md`. Live HTTPS support is gated on the BJ-017 evidence; until that gate passes, `typesafe` is reported unavailable by `provider-info` with a precise reason and performs zero network calls.

## v0.4.0 review on Blood 0.0.30

- Pinned spec digest remains `9effe21f1d0faf71176670bed554232678652a0332784f136649619dc989d917`
  (`docs/spec/typesafe-openapi.json`, OpenAPI 3.1, info.version 0.2.0).
- Endpoints, auth header (`Authorization: Bearer`), request/response
  envelopes, error envelopes 400/422, primitive semantics and image/box rules
  are unchanged from the pinned contract; no streaming, pricing or additional
  endpoints were invented.
- Local conformance/golden tests remain green; no live contract drift was
  observed because no live request was authorized or made. Drift checks
  against the upstream URL remain an explicitly approved live-adjacent step.
- Client capability metadata now matches protocol limits exactly
  (`max_choice_options: 255`, `max_score_levels: 10`).
- Error mapping remains typed: 401/403 authentication, 429 rate limit, 5xx
  server, other 4xx client request, malformed body wire error, transport
  failure separate with no HTTP status; messages are redacted and exit codes
  remain 0 accepted, 3 rejected, 2 usage/contract/capability, 1 execution.
