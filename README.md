# <img src="assets/icon.png" width="64" height="64" align="middle" alt=""> toolshed

My personal Agent Skills for Claude Code and Codex. Treat it like
dotfiles: I update it when I choose, breaking changes are normal, and
there are no stability or compatibility promises. You're welcome to
clone it, fork it, install plugins, or copy any piece into your own
setup — just don't expect anything in here to stay still.

The portable skill bodies live under `plugins/<plugin>/skills/`. Each
harness loads them through its own marketplace metadata.

## Installation

### Claude Code

Add the marketplace:

```bash
claude plugin marketplace add richhaase/toolshed
```

Install a plugin:

```bash
claude plugin install memento@toolshed
```

Inside Claude Code, the equivalent commands are:

```text
/plugin marketplace add richhaase/toolshed
/plugin install memento@toolshed
```

### Codex

Add the marketplace:

```bash
codex plugin marketplace add richhaase/toolshed
codex plugin add memento@toolshed
codex plugin add actuary@toolshed
codex plugin add ostrich@toolshed
codex plugin add docent@toolshed
```

Codex reads `.agents/plugins/marketplace.json` and each plugin's
`.codex-plugin/plugin.json`.

For local development:

```bash
codex plugin marketplace add /path/to/toolshed
```

## Runtime requirements

The skill instructions themselves are Markdown. Optional bundled helpers use
Node.js (dependency-free JavaScript), Bash, and Git. Install all three to use
the complete Memento workflow and the repository validation/privacy gates.
Memento also expects standard Unix utilities; its health check uses `rg` when
available and falls back to `grep`. Docent has its own requirements, listed
in its [plugin guide](plugins/docent/README.md).

The host agent may use its own configured tools for workflow steps, including
network access described by a skill. Apart from Docent, bundled helper scripts
do not install packages or make network requests on their own. Docent's setup
script installs Node packages and a Chromium build, and its first narrated
build downloads Python packages and the voice model, all into
`~/.cache/docent`; see the [Docent guide](plugins/docent/README.md).

## Plugins

### <img src="plugins/memento/assets/icon.png" width="48" height="48" align="middle" alt=""> [Memento](plugins/memento/) — Personal Memory Base

Multi-layer cache memory base with automated compilation. Treats knowledge
like a cache hierarchy: L2 (wiki, opened on demand from `wiki/INDEX.md`) ->
L3 (sources, cold storage). `AGENTS.md` carries rules and the entity registry,
never compiled status. Claude Code uses a thin `CLAUDE.md` entrypoint that
imports `AGENTS.md`. Includes setup, compilation, read-only
health checks, session capture, active interview, and follow-up queue review.

Memento can be installed globally while the actual wiki lives in one configured
data root. Set `MEMENTO_ROOT=/path/to/memento` or add a `.memento-root` file to
a project repo; the bundled `skills/_shared/scripts/memento-root` and
`skills/_shared/scripts/memento-run` helpers make each skill operate from the
resolved root instead of assuming the current repo is the Memento.

### <img src="plugins/actuary/assets/icon.png" width="48" height="48" align="middle" alt=""> [Actuary](plugins/actuary/) — Skill Audit

Audit Agent Skill design against the agentskills.io specification, named Claude
and Codex profiles, and evidence-backed authoring criteria. The `skill-audit`
skill uses a deterministic analyzer for portable L1 and structural L2 evidence,
then applies ranked L3 craft judgment. An optional privacy review reports
disclosure risks without producing a release or task-success verdict.

### <img src="plugins/ostrich/assets/icon.png" width="48" height="48" align="middle" alt=""> [Ostrich](plugins/ostrich/) — Deliberate Distraction

The `head-in-sand` skill offers a break from overwhelming or unwanted work
through one agent-chosen tangent.
Ostrich silently excludes the active work cluster, uses optional random domain
prompts to widen a quality-ranked candidate pool, then delivers one coherent,
self-contained five-to-ten-minute diversion. It learns broad preferences
through a bounded ledger without retaining the work context that prompted the
break.

### <img src="plugins/docent/assets/icon.png" width="48" height="48" align="middle" alt=""> [Docent](plugins/docent/) — Narrated Walkthrough Videos

The `walkthrough` skill explains software with a short narrated video, in three
modes: a change walkthrough of a branch, pull request or release (with before
and after), a tour of a whole web app or command-line tool, and a deep dive
into a backend codebase or data pipeline using animated diagrams and
highlighted source. Docent runs the real software locally, records with
Playwright, narrates with a local voice model, and assembles a captioned 1080p
MP4 with ffmpeg. It needs Node.js,
ffmpeg, Python 3 and uv; see the [plugin guide](plugins/docent/README.md) for
setup.

## Distribution layout

| Harness | Marketplace metadata | Plugin manifest | Context |
| --- | --- | --- | --- |
| Claude Code | `.claude-plugin/marketplace.json` | `plugins/*/.claude-plugin/plugin.json` | `CLAUDE.md` |
| Codex | `.agents/plugins/marketplace.json` | `plugins/*/.codex-plugin/plugin.json` | `AGENTS.md` |

Keep plugin behavior in `SKILL.md`; keep wrappers thin. For Memento consumer repos,
`AGENTS.md` is the canonical shared context and vendor entrypoints should only
adapt their harness to it.

Plugin and skill icons reuse packaged assets. See the [desktop icon guide](docs/icon-prompts.md#desktop-icon-surfaces)
for supported surfaces and host limitations.

## License

[MIT](LICENSE)
