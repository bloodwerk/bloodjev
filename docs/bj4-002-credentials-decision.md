# BJ4-002 credential backend investigation and decision

Status: **environment-only operation; persistent storage BLOCKED on explicit
maintainer approval.** No FFI, subprocess helper, new capability or runtime
dependency was added.

## Findings at Blood 0.0.30

| Candidate | Finding | Disposition |
|---|---|---|
| Linux Secret Service / OS keyring | `blood pkg search` exposes no keyring/secret-service package in the pinned catalog. Host binaries such as `secret-tool` are present, but using them would add a subprocess dependency, a non-Blood IPC parser and desktop-session assumptions. No audited Blood credential-store package exists. | Not available; do not shell out for secrets. |
| Protected file store | Reliable ownership/effective-UID checks, descriptor-relative no-follow operations and secure temporary creation need `std.os.Libc`/native FFI or additional std capabilities. The current package does not grant those capabilities, and the brief requires explicit approval before adding them. | Proposed option only; not implemented. |
| Environment only | `BLOODJEV_API_KEY` is already read at the send boundary behind the closed gate. It requires no filesystem writes, works across processes under the user's environment and keeps secrets out of config, argv and artifacts. | Current approved-safe default. |

## Protected-file fallback design (for future approval)

Only after explicit approval, and only as an explicit opt-in:

- Store outside the repository under the user config directory
  (`$XDG_CONFIG_HOME/bloodjev` or `$HOME/.config/bloodjev`).
- Require an owner-verified `0700` directory and `0600` regular file; reject
  symlinks, unsafe parent components, unexpected file types and foreign
  ownership.
- Use descriptor-relative no-follow operations where the platform exposes
  them; otherwise document that path-based checks cannot prevent a hostile
  same-user parent swap.
- Bound reads to 4 KiB, validate no empty/control-byte values, take an
  exclusive lock, create an exclusive mode-0600 temp file in the same
  directory, write, then atomically rename. Document that permissions are not
  encryption and durability across power loss is not promised without fsync.
- Failed replacement must preserve the previous credential where possible;
  logout deletes only the selected local slot.

Threat model limitation: same-user processes can read files owned by that user
and can race path-based checks; permissions are not encryption. The store
never promises zeroization.

## Resolution contract implemented now

`src/auth/credentials.blood` defines `CredentialSource` and the ordered
resolver:

1. explicitly selected supported source (`Explicit`),
2. `BLOODJEV_API_KEY` (`Environment`),
3. selected profile stored credential (`Stored`).

The selected source is validated (4 KiB maximum, nonempty, no control bytes).
An invalid selected value fails typed (`InvalidSecret`/`SecretTooLarge`) and
never falls through to a lower-precedence source. Store errors are typed
(`ProtectedFileUnavailable`, etc.) and never contain secret bytes. `Secret`
still has no `Show` or JSON implementation.

Binding: credentials are tied to provider/origin. Config only accepts
`provider = "typesafe"` and `base_url = "https://api.typesafe.ai"`; arbitrary
base URLs cannot inherit the production key.

## CLI behavior in this build

- `auth login` remains blocked by `auth_login_preflight()` before any terminal
  prompt or stdin read, because the live gate has not been decoupled from
  local credential import by maintainer decision.
- `auth status` is local-only, reports source/backend/presence/gate/reason,
  validates environment presence without printing the value, and never makes
  a network call.
- `auth verify` (alias of `auth test`) is an explicit live operation and is
  blocked with zero network calls while BJ-017 is closed.
- `auth logout` reports local removal state and whether
  `BLOODJEV_API_KEY` remains active; it does not imply provider revocation and
  never deletes environment state.

## Approval still required

1. Approve or reject a persistent backend and any new native capabilities.
2. Decide whether local-only credential import may be decoupled from the live
   gate. Until then login stays blocked before key input.

No persisted credential, test sentinel or real key is stored in the repository.
