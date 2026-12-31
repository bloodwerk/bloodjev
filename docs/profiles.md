# Configuration and profiles

BJ3-003 adds a typed schema-1 profile model, config load/save API, and internal profile operations. The CLI profile commands are tracked separately and are not available yet. Filesystem failures use typed config I/O or permission errors, and unknown selected profiles return an explicit unknown-profile error.

## Location and scope

The currently implemented location behavior is Linux-only:

- A nonempty absolute `XDG_CONFIG_HOME` selects `$XDG_CONFIG_HOME/bloodjev/config.toml`.
- If `XDG_CONFIG_HOME` is unset or empty, a nonempty absolute `HOME` selects `$HOME/.config/bloodjev/config.toml`.
- Missing both usable locations returns a typed `MissingConfigHome` error. Relative paths and paths containing a `..` component are rejected. The selected path is never searched relative to the repository or current working directory.

macOS and Windows support are not claimed. The configuration contains no API key. `credential_ref` is only a profile-scoped reference for the separate credential-store work; it is not a credential and no store is read by these operations.

## Schema and validation

```toml
schema_version = 1

[default]
profile = "personal"

[profiles.personal]
provider = "typesafe"
base_url = "https://api.typesafe.ai"
model = "jev-latest"
timeout_ms = 30000
credential_ref = "bloodjev/personal"
```

Only schema version 1 and the `default` and `profiles` tables are accepted. Unknown keys fail parsing. `provider` and `base_url` are required for each named profile. `model`, `timeout_ms`, and `credential_ref` are optional; an omitted timeout uses the 30,000 millisecond default. Profile names are 1 to 63 ASCII bytes, start with an ASCII letter or digit, and continue with ASCII letters, digits, `_`, or `-`. Names are never used as paths or shell arguments.

The supported provider is `typesafe`, and the only accepted production origin is exactly `https://api.typesafe.ai`. Environment or SDK overrides that name another provider or origin fail validation. Test endpoints require a separate test-only constructor and are not part of this configuration API.

Timeouts are 1,000 through 120,000 milliseconds inclusive. The built-in timeout is 30,000 milliseconds. Model names are nonempty, at most 255 bytes, and cannot contain ASCII control bytes. A model value is not proof of current service availability; this layer does not discover models, substitute one, or make a network request.

When set, `credential_ref` must be `bloodjev/<profile-name>`. It carries no secret material.

## Resolution

Profile selection is:

1. Explicit SDK or CLI profile name.
2. `BLOODJEV_PROFILE`.
3. The configured `[default].profile`.
4. The built-in `default` profile when none is configured.

For nonsecret fields, precedence is explicit override, documented environment override, selected profile, then built-in default. Supported environment overrides are `BLOODJEV_PROVIDER`, `BLOODJEV_BASE_URL`, `BLOODJEV_MODEL`, and `BLOODJEV_TIMEOUT_MS`. Empty or invalid values fail closed. There is no fallback to another named profile.

The built-in profile uses provider `typesafe`, the exact default origin, a 30-second timeout, no model, and no credential reference. Selecting a model remains an explicit configuration or caller decision.
Creating a named profile does not silently select it. With no configured default, resolution continues to the built-in profile until an explicit profile is chosen.

## File safety

Reads are bounded to 1 MiB and use the standard library's no-follow regular-file read. Existing path components are checked with `lstat`; symlink components and non-directory parents are rejected. The config directory is created with mode `0700`, and existing config directories with group or other permissions are rejected. New files are created as exclusive siblings with mode `0600` and renamed atomically into place. Concurrent writers can replace one another, but readers see a complete old or new document, not a partially written document. The last successful rename wins. Writes do not claim `fsync` durability.

The available `std.sys.Fs` interface does not expose directory-fd-relative operations. Component checks and file operations are therefore path-based and do not claim protection against a hostile same-user process replacing a parent directory between the check and operation. That stronger race-resistant guarantee needs a separately reviewed platform-specific backend.
