# SDK example: typed box localization

Localizes an object in a validated image asset and returns normalized
coordinates, or the documented no-detection result. Coordinates are validated
(in range, ordered) before they reach rendering code.

## Sample input

`sample.txt` holds the question and asset description.

## Commands

```text
# offline: run the example against the scripted transport
blood test 'example box returns normalized coordinates'

# live: inject a profile-backed client (JevClient.from_profile). Image upload
# requires explicit operator consent and is blocked while the transport gate
# is closed in 0.3.0
```

## Expected output shape

`box: top=.. bottom=.. left=.. right=..` or
`no detection (documented result; no coordinates are invented)`.

## Input limits and errors

One validated image asset (PNG/JPEG, bounded size and dimensions; see the
BloodVision application for the full media rules). Inverted or out-of-range
coordinates fail closed (`.Wire`); nothing is invented or clamped.

## Privacy and cost

A live call uploads the image asset to the provider: one request per call.
Upload requires explicit consent. Provider pricing is external to BloodJev;
no cost claims are made.
