# Index, connection graph, and hot set

Read this reference before Steps 5.6–7. It defines graph failure behavior,
INDEX metadata, the incremental orchestration sequence, and safe hot-set
rendering.

## Contents

- [Step 5.6: Connection graph](#step-56-connection-graph)
- [Step 6: INDEX.md](#step-6-indexmd)
- [Incremental orchestration](#incremental-orchestration)
- [Step 7: AGENTS.md hot set](#step-7-agentsmd-hot-set)

## Step 5.6: Connection graph

After evidence reconciliation, recompute reverse edges and per-page in-degree
from current `[[wikilinks]]` and `related:` fields. The helper writes nothing:

```bash
GRAPH_JSON="$(mktemp "${TMPDIR:-/tmp}/memento-graph.XXXXXX")"
node ../_shared/scripts/build-graph --root "$MEMENTO_ROOT" --json > "$GRAPH_JSON"
echo "graph: rc=$? json=$GRAPH_JSON"
```

Retain the printed path for Step 7; a later command cannot recompute it.

This step is fail-open because the graph protects no hard invariant. On nonzero
exit, warn, omit rediscovery in Step 7, and continue compiling and committing.
See `../_shared/references/connection-graph.md` for edge, staleness, and query
semantics.

## Step 6: INDEX.md

Catalog every wiki page by entity type using `templates.md`. Per-type columns
come from registry frontmatter plus Summary, Last Updated, and Pinned.

Preserve manual `pinned` entries and the `rediscovery_recent` rotation cursor.
Add new pages but never auto-pin them. INDEX is the only compile-metadata
surface. On each successful compile update:

- `last_compiled` to today's date
- `last_compile_commit` to the compile-start `COMPILE_BASE_SHA` (omit only for
  non-Git roots)
- each page row's `Last Updated`

The start SHA accurately describes the synthesized tree even if Step 8 has no
commit. Never append `<!-- Compile run ... -->` comments; the local commit is
the durable run record.

## Incremental orchestration

1. Resolve the ordinary change set from the start SHA and INDEX baseline, then
   run the lifecycle impact scan. Stop current only when the active change set
   and lifecycle `affected_pages` are both empty.
2. Read active changed sources plus the impact report's readable old, remaining
   active, and linked replacement sources in one batch, using `touches` where
   present.
3. Build actively changed entities, union those pages with lifecycle-affected
   pages, then read that exact affected-page union in one batch.
4. Batch Class-A edits and concurrently dispatch at least three Class-B pages;
   wait for every page writer.
5. Reconcile evidence, build the graph fail-open, and write INDEX while
   preserving `pinned` and `rediscovery_recent`.
6. Rebuild the AGENTS hot set, optionally render rediscovery, advance the cursor,
   and write AGENTS.md.
7. Run the eval gate. Restore on fail/error; otherwise commit only `wiki/`,
   `AGENTS.md`, and `sources/eval/runs/`. Clean the snapshot after restore,
   successful commit, or an expected skip.

Keep accumulated content and omit compile-run HTML comments. Target 5–6
orchestrator roundtrips: scope, source read, page read, page writes, index/hot
set, gate/commit. Concurrent Class-B generation makes wall time track the
slowest page rather than their sum.

## Step 7: AGENTS.md hot set

Rebuild only the dynamic hot set in canonical `AGENTS.md`; `CLAUDE.md` remains
a thin harness entrypoint and never receives a duplicate.

1. From INDEX read pages, `Last Updated`, `pinned`, and `rediscovery_recent`.
   For automatic recency selection, retain only pages whose `sources:`
   frontmatter resolves to at least one current active source. A page with no
   active evidence is historical-only even if this compile just updated it.
   Also drop from automatic selection any page whose own `status:` frontmatter
   begins with a not-current value (`retired`, `archived`, `deprecated`,
   `superseded`, `completed`, `closed`, `cancelled`, `canceled`, `abandoned`,
   `inactive`), matched on the leading word, so `closed-won` stays current. The
   Step 5.6 graph reports these pages as `not_current: true`; if the graph
   failed, read the page frontmatter.
2. Find `<!-- HOT SET START -->` and `<!-- HOT SET END -->` in AGENTS.md.
3. Include every pinned page. An explicit pin may include a historical-only or
   not-current page; label its one-line summary as historical or with its
   status. Never select a historical-only or not-current page merely for
   recency. Fill each entity type's remaining rows (five minus its pins) from
   the eligible pages in this order:

   1. `Last Updated`, newest first.
   2. Newest active source, newest first. A source's day is its `date:`
      frontmatter, else the leading date in its filename. A `THHMM` or
      `THHMMSS` filename stamp adds a time only when the filename date equals
      that day; otherwise the time is 00:00:00. Sources that are missing,
      `status: superseded`, or `status: archived` do not count. File
      modification time and Git history are never used.
   3. In-degree from the Step 5.6 graph, highest first.
   4. Slug, ascending.

   Take the order from the helper; do not re-rank it:

   ```bash
   node ../_shared/scripts/build-graph --root "$MEMENTO_ROOT" --hot-set --json
   ```

   Each INDEX section reports `pinned`, `selected` (the fill rows, in order),
   the full `ranked` list with every key, and `excluded` counts. The helper
   applies the step 1 exclusions itself. If it exits nonzero, warn, rank by
   hand with keys 1, 2, and 4, and say so in the compile report; this never
   blocks a compile.

   Cap at five rows per entity type and about 20 rows total. The helper applies
   only the per-type cap. When trimming toward the total, drop rows only from
   the bottom of a type's `selected` list.
4. Render name, one-line summary, and wiki link using `templates.md`; replace
   only content between markers. Write each Summary to the rules below.
5. If the Step 5.6 graph succeeded, compute rediscovery:

   ```bash
   node ../_shared/scripts/build-graph --root "$MEMENTO_ROOT" --rediscover \
     --exclude "$EXCLUDE" --cold-days 60 --k 2 --json
   ```

   `$EXCLUDE` is pinned slugs plus recency-hot-set slugs plus
   `rediscovery_recent`. The helper never picks a not-current page. Render at
   most two picks and at most one per type,
   between balanced `<!-- REDISCOVERY START/END -->` markers nested inside the
   hot set. Each row contains name, why surfaced, and wiki path.
6. Rediscovery is additive headroom: it never consumes the per-type or total
   hot-set budget. If the graph failed, there are no picks, or markers would be
   unbalanced, omit the entire block.
7. Prepend selected slugs to INDEX `rediscovery_recent` with one targeted Edit;
   keep a FIFO depth of four.

### Summary rules

Both harnesses load the hot set into every session, and agents read it as
current fact. A Summary that records tracker state goes stale within hours, and
agents then repeat it and raise those items in unrelated answers. So a Summary
carries only content that stays true until a later decision changes it:

- What the entity is.
- Its current role, goal, or owner.
- Recent decisions, each with its date: "Decided X on Dec 4".

Never write any of these into a Summary, with or without an `as of` date:

- PR, review, approval, merge, or CI state ("#41 approved by Dana", "changes
  requested", "awaiting review", "checks failing").
- Ticket or issue status ("in progress", "blocked", "moved to QA").
- Open-ask or waiting-on status ("Lee's reply outstanding as of the sync",
  "check GitHub").

If the INDEX summary for a page carries such state, drop that clause from the
hot-set row rather than copying it. A dated, finished event may stay when it
records a decision ("Shipped the v2 importer on Nov 18"); a PR or ticket number
may appear only as a stable name, never with its state.

| Avoid | Write instead |
|-------|---------------|
| Orbit export rewrite; #212 and #214 approved by Dana, changes requested on #215, Sam's reviews outstanding as of the sync; check GitHub. | Orbit export rewrite, owned by Dana; replaces the nightly CSV job. Decided to stream exports instead of batching on Dec 4. |
| Lantern onboarding epic, in progress; LAN-88 blocked on design. | Lantern onboarding epic; goal is self-serve setup for new teams. Decided to drop SSO from v1 on Nov 30. |

If HOT SET markers are missing, append a balanced pair to AGENTS.md, then render
inside it. Never modify text outside those markers. Regenerate the hot set and
optional nested rediscovery block as a unit. An unbalanced rediscovery pair is
not certifiable by Gate-0, so omit it rather than emitting malformed state.
