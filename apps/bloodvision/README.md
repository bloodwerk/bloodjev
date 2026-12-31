# BloodVision: multimodal inspection

One bundle request inspects a local image (category, anomaly, condition and
two localizations). The report embeds the image in a self-contained SVG with
escaped labels and a coordinate overlay. Synthetic fixture detections are
labeled as such and never presented as real model output.

## Real input

One JSON document via `--input FILE` or `--context JSON`
(`apps/bloodvision/sample-scene.json`):

- `image` (string, required, max 4096 bytes): a local PNG or JPEG path.
  The image is validated locally (format, size, dimensions) and embedded.
- `context` (string, required, max 65536 bytes): free text, treated as data
  and escaped in the SVG caption.

## Commands

```text
# offline: exact-match fixture execution (sample fixtures included)
bloodjev demo run bloodvision --case custom --provider fixture \
  --fixtures tests/fixtures/demos/bloodvision --input apps/bloodvision/sample-scene.json

# canned fixture cases
bloodjev demo run bloodvision --case red-component --provider fixture

# live: explicit live selection only; blocked while the transport gate is closed.
# Live image upload requires explicit operator consent and is not available in 0.3.0.
bloodjev demo run bloodvision --case custom --provider typesafe --input apps/bloodvision/sample-scene.json
```

## Expected output shape

A report with image metadata, the four judgment groups, the detection line
(box coordinates rendered as an SVG overlay or `no detection` when the
anomaly probability is below threshold) and the self-contained
`data:image/...;base64,` SVG. Exactly one request per run.

## Input limits and errors

Image up to 4 MiB, PNG/JPEG only, dimension-bounded; malformed or unsupported
media fail with typed codes (`image.malformed`, `image.unsupported_format`,
`image.dimensions_exceeded`, `image.read_failed`). Invalid box coordinates
fail closed (`image.invalid_bounds`). Markup in `context` is escaped, never
executed.

## Privacy and cost

The image leaves the machine only on a live run, and live image upload
additionally requires explicit consent (not available while the transport
gate is closed). Local runs read only the image file you name. Provider
pricing is external to BloodJev; no cost claims are made.
