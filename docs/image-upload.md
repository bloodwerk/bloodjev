# Image input and upload consent

BloodVision and the box SDK primitive take a local image asset. All image
handling is validated before any request work.

## Local validation (always)

- Formats: PNG or JPEG, detected against the declared format (mismatch is a
  typed error).
- Size: 4 MiB maximum (`image.too_large` beyond it); dimensions are bounded
  (`image.dimensions_exceeded`); zero dimensions are malformed.
- The image is embedded into self-contained SVG reports with escaped labels;
  markup in context text can never become elements.

Errors: `image.malformed`, `image.unsupported_format`,
`image.format_mismatch`, `image.dimensions_exceeded`, `image.invalid_bounds`,
`image.read_failed`. All are typed and exit 2 (usage/capability) at the CLI.

## Upload consent (live only)

An image leaves the machine only on a live call, and live image upload
additionally requires explicit consent:

- CLI applications: live mode is blocked in 0.3.0; the application README
  documents that upload consent will be required before any image transfer.
- Playground: `:image FILE` on a live session states that the file would be
  uploaded; `:confirm-upload yes` is required before `:execute`, and the
  refusal is a typed zero-request failure.

No image is uploaded by any offline command, ever. The request budget is
displayed before execution (one provider call per decision or bundle).

## Cost and privacy

Live image upload is a single request containing the image bytes; BloodJev
makes no retry and no second request. Image content may be sensitive: treat
uploads like any external disclosure and check provider retention terms
before enabling live use.
