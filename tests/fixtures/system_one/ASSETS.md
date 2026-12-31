# Fixture asset provenance

## `synthetic/workbench.png`

- Origin: original synthetic asset generated for BloodJev 0.2.0 by a
  deterministic local script (pure Python PNG encoder, no external data).
- License: Apache-2.0, same as this repository. Not derived from any
  photograph, dataset, or third-party work.
- Nature: synthetic 64x48 test image, not a real workbench photo. It must never
  be presented as genuine photography or as real model input.
- Known geometry (pixels):
  - background: dark gray (52, 48, 44)
  - red rectangle (demo detection target): x 12..43, y 10..31 inclusive
  - green strip: x 4..59, y 40..45 inclusive
- Normalized coordinates of the red rectangle (fractions of width/height):
  - left 0.1875, right 0.6875 (44/64), top 0.2083333 (10/48), bottom 0.6666667 (32/48)
