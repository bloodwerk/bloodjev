# Showcase index

One command runs every demo offline from a clean checkout, without credentials
or network:

```sh
blood build -o target/bloodjev
target/bloodjev demo NAME --case CASE --provider fixture
target/bloodjev demo NAME --case help        # lists cases
```

All fixture values are synthetic authored data, labeled in every report. The
whole showcase:

```sh
for demo in bloodguard bloodrouter bloodvision bloodui bloodaudit bloodsearch bloodsentinel bloodreplay; do
  for case in $(target/bloodjev demo "$demo" --case help --provider fixture | sed -n 's/^  //p'); do
    target/bloodjev demo "$demo" --case "$case" --provider fixture > "/tmp/${demo}-${case}.txt"
  done
done
```

Default-offline summary runner (all eight apps, fixture provenance, zero
provider calls):

```sh
target/bloodjev showcase
target/bloodjev showcase --provider typesafe --budget 2 --consent  # blocked while BJ-017 is closed
```

A live batch requires both explicit `--consent` and `--budget N`, stops at the
cap and fails before any request while the gate is closed. No live showcase
budget is authorized by the repository; live tests assert schema/invariants
only when separately approved.

| Demo | What it shows | Key expected outputs |
|---|---|---|
| `bloodguard` | semantic screening + deterministic deny-by-default authorization | `safe-read`: allow (0.97); `config-modify`: review (0.68); `db-delete`: deny (0.02); `missing-authority`: deny despite 0.95; `unknown-operation`: deny; `injected-instruction`: text treated as data; `malformed-response`/`transport-failure`: fail closed |
| `bloodrouter` | exhaustive enum dispatch, probability chart | `engineering` (failed database migration) routes to engineering at 0.94; ties and low confidence -> review with zero handler invocations; unknown label and bad distribution fail closed |
| `bloodvision` | multimodal inspection, self-contained SVG | red rectangle maps to `x=12 y=10 width=32 height=22`; green strip to `x=4 y=40 width=56 height=6`; `no-detection` draws no overlays; invalid coordinates fail closed |
| `bloodui` | typed adaptive interfaces | travel/equipment/leave forms with deterministic form state; ambiguous and low-confidence -> notice only; hostile field text escaped in HTML |
| `bloodaudit` | repository quality report | recorded diagnostics separated from semantic observations; secrets/binaries excluded; uncertain observations flagged |
| `bloodsearch` | lexical retrieval + semantic reranking | `migration-failure`: d01-migration then d04-deploy; `no-relevant`: no relevant documents; zero requests when no candidates |
| `bloodsentinel` | untrusted content screening | benign and quoted instructions pass; injection blocks; suspicious/uncertain review; deterministic layers block despite benign classification |
| `bloodreplay` | reproducible decisions | exact replay with threshold equality; stricter policy flips outcome on linked reevaluation; corrupted/unknown/mismatched records rejected |

Every report ends with the fixed explanation of why typed judgments matter:
probabilities are untrusted hints; typed results feed deterministic code that
owns facts, rules and control flow.
