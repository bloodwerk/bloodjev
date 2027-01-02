# Credentials

## Current boundary

BloodJev does not currently have an OS keyring integration. No supported Secret Service, Keychain, or Credential Manager dependency was found in the pinned Blood package set. The in-memory store is available for tests and explicitly scoped process use.

Persistent credential storage is unavailable in the current package. The internal `protected_file_store_opt_in()` returns `ProtectedFileUnavailable` and creates no files. The standard `std.sys.Fs` interface checks path modes and symlinks but does not expose file ownership. Checking the effective user and file owner would require `std.os.Libc`, which would add the package's FFI capability. That native capability has not been approved, so BloodJev refuses the plaintext fallback rather than claim ownership protection it cannot verify. There is no automatic downgrade, and no offline credential-import feature.

A future protected-file implementation must remain an explicit opt-in, store outside the repository under the user configuration directory, verify effective-user ownership and `0700`/`0600` permissions, reject symlinks and non-regular files, and use bounded no-follow reads, locking, secure temporary files, and atomic replacement. File permissions are not encryption. Atomic rename does not promise `fsync` durability. Component checks and no-follow final opens alone do not prevent a hostile same-user process from swapping a parent directory between validation and a path operation. Linux is the validated platform; macOS behavior is not currently claimed as tested.

## Secret handling

`Secret` wraps `std.Redacted<str>` and deliberately has no `Show` or JSON implementation. Its display and serialization are not part of the credential interface. `Secret.expose` is an explicit borrowing operation for an authorized send boundary. The runtime does not guarantee that all temporary string or byte copies are zeroized, so BloodJev makes no guaranteed-zeroization claim.

Credential values are bounded to 4 KiB and reject empty strings and control bytes. These checks are local safety limits, not provider validation. Store errors do not include secret contents. In-memory `status` only reports local presence; it does not make a network request or print a credential.

## Login gate

Live TypeSafe transport remains blocked. `auth_login_preflight()` returns `LiveGateClosed` before any input operation. It does not prompt, read stdin, inspect credentials, or call the network. A later CLI login handler must call this preflight before using either the no-echo terminal reader or bounded stdin reader. Storing a value is not evidence that it was verified.

The internal terminal reader uses `std.sys.Tty.prompt_no_echo` with a fixed maximum length. Piped stdin is read with a bounded loop. These readers are not reached while the live gate is closed. CLI command wiring and verified login remain separate work.

## v0.4.0 status

The ordered resolver contract (explicit > `BLOODJEV_API_KEY` > profile stored)
is implemented in `src/auth/credentials.blood` with fail-closed validation.
`auth status` reports local source/backend/presence/gate without values;
`auth verify` is an alias of `auth test`. Persistent storage remains blocked
pending maintainer approval; the decision and threat model are in
[docs/bj4-002-credentials-decision.md](bj4-002-credentials-decision.md).
