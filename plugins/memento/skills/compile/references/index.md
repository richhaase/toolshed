# INDEX.md and incremental orchestration

Read this reference before Step 6. It defines INDEX metadata, the INDEX
Summary rules, and the incremental orchestration sequence.

## Contents

- [Step 6: INDEX.md](#step-6-indexmd)
- [Summary rules](#summary-rules)
- [Incremental orchestration](#incremental-orchestration)

## Step 6: INDEX.md

`wiki/INDEX.md` is the Memento's entry point: agents open it on demand to find
the right wiki page. Compile writes nothing into `AGENTS.md`; no part of the
wiki is copied into an always-loaded agent entrypoint.

Catalog every wiki page by entity type using `templates.md`. Per-type columns
come from registry frontmatter plus Summary, Last Updated, and Pinned.

Preserve manual `pinned` entries. Add new pages but never auto-pin them. If a
legacy `rediscovery_recent` key is present, drop it; compile no longer
maintains it. INDEX is the only compile-metadata surface. On each successful
compile update:

- `last_compiled` to today's date
- `last_compile_commit` to the compile-start `COMPILE_BASE_SHA` (omit only for
  non-Git roots)
- each page row's `Last Updated`

The start SHA accurately describes the synthesized tree even if Step 8 has no
commit. Never append `<!-- Compile run ... -->` comments; the local commit is
the durable run record.

## Summary rules

Agents read INDEX summaries to decide which page to open, and may repeat them
as fact. A Summary that records tracker state goes stale within hours. So each
Summary cell carries only content that stays true until a later decision
changes it:

- What the entity is.
- Its current role, goal, or owner.
- Recent decisions, each with its date: "Decided X on Dec 4".

Never write any of these into a Summary, with or without an `as of` date:

- PR, review, approval, merge, or CI state ("#41 approved by Dana", "changes
  requested", "awaiting review", "checks failing").
- Ticket or issue status ("in progress", "blocked", "moved to QA").
- Open-ask or waiting-on status ("Lee's reply outstanding as of the sync",
  "check GitHub").

That state belongs on the wiki page with its `as of` qualifier, and its
current value lives in GitHub, Jira, and similar systems. A dated, finished
event may stay when it records a decision ("Shipped the v2 importer on Nov
18"); a PR or ticket number may appear only as a stable name, never with its
state. A page whose own `status:` marks it retired or closed says so in its
Summary.

| Avoid | Write instead |
|-------|---------------|
| Orbit export rewrite; #212 and #214 approved by Dana, changes requested on #215, Sam's reviews outstanding as of the sync; check GitHub. | Orbit export rewrite, owned by Dana; replaces the nightly CSV job. Decided to stream exports instead of batching on Dec 4. |
| Lantern onboarding epic, in progress; LAN-88 blocked on design. | Lantern onboarding epic; goal is self-serve setup for new teams. Decided to drop SSO from v1 on Nov 30. |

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
5. Reconcile evidence, then write INDEX while preserving `pinned`.
6. Run the eval gate. Restore on fail/error; otherwise commit only `wiki/` and
   `sources/eval/runs/`. Clean the snapshot after restore, successful commit,
   or an expected skip.

Keep accumulated content and omit compile-run HTML comments. Target 5–6
orchestrator roundtrips: scope, source read, page read, page writes, index,
gate/commit. Concurrent Class-B generation makes wall time track the slowest
page rather than their sum.
