# Package consumption, distribution and installation

Verified with Blood 0.0.30 on Linux x86_64 (the only tested platform). Every
claim below was checked against the actual tooling; nothing here is inferred
from documentation that was not confirmed by running the commands.

## Version reconciliation (BJ3-011)

The manifest version remains `0.3.0` (v0.4.0 prerelease draft, blocked release
criteria). On Blood 0.0.30 the CLI entry was split into the `cli_app` member
(`bloodjev_cli.main`) so the `bloodjev` library package has no host-providing
main and remains consumable from external packages.

## Registry publication: blocked

The Blood 0.0.30 toolchain has no publication command. `blood --help` lists
`new`, `check`, `test`, `build`, `run`, `lint`, `map`, `show`, `profile`,
`bench`, `pkg` and `toolchain`; `blood pkg` covers
`add|remove|update|lock|fetch|why|info|search` only. The package catalog
(`blood pkg search`) is a built-in first-party set (toml, csv, json-related
packages and similar); `blood pkg search bloodjev` reports
`no first-party packages match 'bloodjev'`.

**Release criterion: package-registry publication is BLOCKED.** BloodJev is
not installable from a registry and this document does not claim
installability. The supported consumption mechanism today is a local path
dependency in a shared workspace, verified below.

## Verified local consumption

A minimal external consumer was built in `bloodjev-consumer/` (a sibling
directory outside the checkout) and verified end to end:

```text
# consumer package.blood (workspace root declares all four members)
Package {
    name: "bloodjev_consumer"
    version: "0.1.0"
    entry: "bloodjev_consumer.main"
    deps: [
        Dep { name: "bloodjev", source: .Path { path: "../bloodjev" }, caps: [.Fs, .Random], allow_ffi: true }
        Dep { name: "tls", source: .Path { path: "../bloodjev/vendor/tls" }, caps: [.Fs] }
        Dep { name: "tls.awslc", source: .Path { path: "../bloodjev/vendor/tls.awslc" }, caps: [.Fs, .Random], allow_ffi: true }
    ]
}

# workspace.blood at the common ancestor
Workspace {
    members: ["bloodjev", "bloodjev/cli_app", "bloodjev/vendor/tls", "bloodjev/vendor/tls.awslc", "bloodjev-consumer"]
    toolchain: "0.0.30"
}
```

Verified steps and results:

1. `blood pkg lock` in the consumer: `1 verified dependencies` (the `toml`
   catalog dependency resolved).
2. `blood check` in the consumer: ok. Capability requirements propagate
   transitively: the consumer must grant `.Fs, .Random` and `allow_ffi`
   because `bloodjev` depends on the `tls.awslc` package.
3. The consumer's `main` imports the public facade by qualified name
   (`bloodjev.JevClient`, `bloodjev.Transport.Scripted`, ...) and executes
   one offline typed decision through an injected scripted transport. On
   Blood 0.0.30 the consumer root `main` must provide
   `{ std.sys.Threads.Live, tls.awslc.Sys, tls.awslc.Live }` and list the
   vendored `tls` / `tls.awslc` path deps; the CLI program lives in the
   separate `cli_app` (`bloodjev_cli.main`) member so the `bloodjev` library
   stays consumable.
4. `blood build consumer.main` produced a native binary; running it
   from `/tmp` and from `/` printed the typed decision and exited 0. The
   binary needs **no runtime assets** and is independent of the current
   working directory.

Constraints found while verifying:

- `blood pkg add --path` only accepts a clean relative subdirectory inside
  the workspace (an absolute path is refused), so cross-tree consumption
  requires the workspace declaration above.
- A path dependency must be a member of one workspace at the common
  ancestor; `bloodjev`'s own members (`cli_app`, `vendor/tls`,
  `vendor/tls.awslc`) must be listed too.
- On Blood 0.0.30 the consumer root `main` must provide
  `{ std.sys.Threads.Live, tls.awslc.Sys, tls.awslc.Live }` and list `tls` /
  `tls.awslc` path deps; JevClient operations require `tls.Tls` even for an
  injected scripted transport. Verified offline consumer build ran from /tmp
  with exit 0 and `offline decision ok: value noul=0.95`.

## Native library dependencies

- `bloodjev` itself is pure Blood plus the `toml` first-party package.
- The live transport backend uses the vendored `tls` (pure Blood TLS state
  machine) and `tls.awslc` packages; `tls.awslc` is a native FFI wrapper
  (`allow_ffi: true`, capabilities `.Fs, .Random`) around the AWS-LC crypto
  library. The transport remains security-gated and is not activated in
  0.3.0.
- The built CLI binary dynamically links only libc (libdl, libpthread,
  libc); no crypto shared library is required at runtime.

## Platform support

Linux x86_64 with glibc is the only tested platform. Build, test (VM and
native engines) and the external consumer probe all ran there. macOS,
Windows, musl and other architectures are untested and unsupported by
claim.

## Packaged assets and exclusions

The distributable unit is the source tree (`git archive HEAD` inspection:
410 entries). Verified contents and exclusions:

- No credentials, `.env` files, local configuration, live recordings,
  `artifacts/`, `target/` or `.bloodjev/` are tracked or archived. The
  `.gitignore` excludes `.env*`, `credentials.toml`, `config.local.toml`,
  `.bloodjev/`, `*.key`, `artifacts/`, `recordings/` and `coverage/`.
- The four filename matches for "credential/secret" are documentation
  (`docs/credentials.md`, `docs/evidence-recording.md`), code
  (`src/auth/credentials.blood`) and one synthetic demo fixture
  (`tests/fixtures/demos/bloodaudit/sample-problem/secrets.env`, containing
  the literal canary `this-must-be-excluded` to test the audit app's
  exclusion rules). No real secret is tracked.
- Fixture bulk (132 files under `tests/fixtures/`) ships with the source
  tree because the test suite and the documented demo commands require it.
  No runtime asset is required by the library or the binaries; a reduced
  distribution may exclude `tests/fixtures/` without affecting runtime
  behavior, at the cost of the test suite and fixture demo runs.

## Live use on an approved build: blocked

Live use requires the BJ-017 transport security gate, which stays closed in
v0.4.0 prerelease (`task-0003`, separate maintainer approval). Verification of live use
on an approved supported build is therefore BLOCKED and no live result is
claimed.
