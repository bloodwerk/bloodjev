# Vendored TLS backend provenance

## Why these sources are vendored

BloodJev 0.3.0 builds its live HTTPS backend (approved option B) from the Blood
packages `tls` and `tls.awslc`. As fetched dependencies their C source
(`tls_shim.c`) cannot compile on this Nix-based development host: Blood 0.0.28's
external-FFI include sandbox requires every included file to resolve under the
package root or the host libc search roots, and Nix's glibc development headers
reach `linux-headers` through cross-store `asm/`, `asm-generic/` and similar
symlinks (`/nix/store/<glibc>/include/asm-generic/errno-base.h` resolves to
`/nix/store/<linux-headers>/...`), which the sandbox refuses with
"resolves outside package root". No manifest mechanism (`include_dirs` must stay
in-package, `-isystem` is not an admitted `c_flags` value) lets a fetched
package extend its trusted include roots. Local packages (workspace members) are
not subject to the external include sandbox, so the two packages are vendored
into this repository as workspace members.

This is a build-distribution workaround, not a cryptographic change: the AWS-LC
binaries are still the SHA-256-pinned prebuilt archives declared by the vendored
`tls.awslc` manifest (`anomalyco/awslc` `v5.19.0-1`, targets linux-x64/arm64,
macos-x64/arm64, windows-x64, ios-arm64/sim, android-arm64), fetched into the
Blood native cache and verified on first use.

## Source and identity

- Upstream: `anomalyco/blood` (MIT license), packages `pkg/tls` and
  `pkg/tls/awslc` at the compiler-matched `v0.0.28` release tag.
- Fetch identity (Blood package cache content hashes):
  - `tls`: `e819c8b5ba13c7f8092233cdf04727fa7374ea8a5cf4ad6a2a654943867ce2b1`
  - `tls.awslc`: `98b8932e6a95c2ff68dc594a4225324963a6cd4fb8377d0703b2c62691bff8a5`
- Copied 2026-12-31 from the verified local fetch cache of `blood 0.0.28`.

## File integrity

`vendor/tls.awslc/` (all byte-identical to the verified fetch):

| File | SHA-256 |
|---|---|
| `live.blood` | `92d232dc112bd7c4a0293049204d1a97bcac11e4cb2451df43136aba5ade885c` |
| `package.blood` | `6e8cd601f7093fef2664c2d97eed14cb80d64e48cc258c182ab821c2784824e3` |
| `README.md` | `ae3e78ab142a271ac042bb7bb7f933015511171ca8fdfb660a5f8c107c5f5eba` |
| `sys.blood` | `798015c78944890f56d6ac6eceef8fc214aa724d7f963c37505479a61aa3e318` |
| `tls_shim.c` | `39012e28de359dfc64919da387f40c9cdc0ee708e3b3977d74fd9b6df119c725` |

`vendor/tls/`: every source file byte-identical to the verified fetch except
`package.blood`, which drops the single line
`test_deps: [Dep { name: "verify" }]` because the vendored copy ships no test
files and the workspace has no `verify` member. Verify against cache hash
`e819c8b5...` when updating.

## Deliberate omissions

- All `*_tests.blood` files of both packages are not vendored; the upstream test
  suites are not part of BloodJev's test run. Upstream verification commands
  remain in the vendored `tls.awslc/README.md`.
- `tls-audit-onboarding.md` and `README.md` of `tls` are kept as documentation.

## Update procedure

1. Fetch the new `tls`/`tls.awslc` versions with `blood pkg add` in a scratch
   package and verify the fetch hash.
2. Replace the vendored files, re-apply the one-line `package.blood` delta to
   `vendor/tls/package.blood`.
3. Re-record SHA-256 values here, run the full suite, and note the new upstream
   tag in this file.

## Licenses

- `tls`, `tls.awslc`, `tls_shim.c`: MIT (anomalyco/blood), kept with the
  vendored sources (see `vendor/tls/tls-audit-onboarding.md` and
  `vendor/tls.awslc/README.md`).
- AWS-LC prebuilt archives: Apache License 2.0 (openssl.org/source/license.html
  governs the OpenSSL-derived tree AWS-LC forks; AWS-LC itself is Apache-2.0).
  License texts for the pinned archive version must be preserved alongside any
  redistributed archives.

## Consumer impact

When BloodJev is itself fetched by another project, the workspace members come
from the fetched tree. Whether the include sandbox then treats them as external
is a measured-at-integration question tracked by `todo-0012`; on FHS-style
systems the fetched upstream packages work directly, and a toolchain fix for
Nix hosts would let this vendoring be dropped in favor of plain `.Blood` deps.
