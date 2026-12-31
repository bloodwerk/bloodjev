# BloodSearch: semantic reranking

Deterministic lexical retrieval over a document corpus with semantic
reranking. Retrieval is local and deterministic (stable tie-break); reranking
issues exactly one request and never hides batch requests. Candidate scores
feed a typed ranking owned by deterministic code.

## Real input

One JSON document via `--input FILE` or `--context JSON`
(`apps/bloodsearch/sample-query.json`):

- `query` (string, required, max 4096 bytes): the search query.
- `documents` (array, optional): local documents
  `{"id": "…", "title": "…", "text": "…"}`, at most 16 entries with
  `id` ≤ 256 bytes, `title` ≤ 1024 bytes, `text` ≤ 65536 bytes each.
  Without `documents`, the built-in sample corpus is used.

## Commands

```text
# offline: exact-match fixture execution (sample fixtures included)
bloodjev demo run bloodsearch --case custom --provider fixture \
  --fixtures tests/fixtures/demos/bloodsearch --input apps/bloodsearch/sample-query.json

# canned fixture cases
bloodjev demo run bloodsearch --case refund-charge --provider fixture

# live: explicit live selection only; blocked while the transport gate is closed
bloodjev demo run bloodsearch --case custom --provider typesafe --input apps/bloodsearch/sample-query.json
```

## Expected output shape

A report with the query, the lexical baseline candidates, the semantic
relevance/rank judgments per candidate, the deterministic final ranking and
the request count (`requests used: 1`, or 0 when lexical retrieval finds no
candidates). No embeddings are computed.

## Input limits and errors

Limits above; missing `query` fails with `input.missing_query`, oversized or
malformed documents with `input.field_too_large` / `input.malformed_json`,
more than 16 documents with `input.too_many_documents`. Reranking failures
fail closed and keep the lexical order.

## Privacy and cost

Live runs send the query and the candidate document texts to the provider in
exactly one request; the rest of the corpus stays local. Documents may contain
confidential text; only retrieved candidates leave the machine, and only on a
live run. Provider pricing is external to BloodJev; no cost claims are made.
