# toolshed

Canonical agent context for this repo, shared across Claude Code and Codex.
`CLAUDE.md` is a thin harness pointer that defers here.

## Repo purpose

Rich's personal Agent Skills toolkit, distributed to Claude Code and Codex
through harness-specific metadata. Treat it like dotfiles — updated when
Rich chooses, breaking changes are normal, no stability or compatibility
promises. The same skill bodies are exposed to both harnesses.

- `.claude-plugin/marketplace.json` — Claude Code marketplace metadata.
- `.agents/plugins/marketplace.json` — Codex marketplace metadata.
- `plugins/<name>/skills/<skill>/SKILL.md` — canonical portable skill bodies.
- `plugins/<name>/.claude-plugin/plugin.json` and
  `plugins/<name>/.codex-plugin/plugin.json` — per-harness plugin manifests.

Skills follow the [Agent Skills](https://agentskills.io) open format.

## Workflow

Use pull requests for changes to this repository:

1. Start a focused `codex/<topic>` branch from up-to-date `main`. Do not commit
   or push changes directly to `main`.
2. Make the change and update affected documentation in the same branch. Run
   checks appropriate to the change. Before every push, explicitly run the
   repository validation and privacy gates below; the pre-push hook is a second
   line of defense, not a substitute.
3. Commit and push the feature branch, then open a pull request against `main`.
   Describe the problem, resulting behavior, validation performed, and relevant
   documentation updates. Use a draft PR while work or verification is incomplete.
4. Review the diff, address review feedback, and resolve CI failures. Keep the
   PR description and documentation current as the implementation changes.
5. Leave the PR open for review. Merge only when the user authorizes it and
   required checks and reviews are satisfied; do not bypass branch protections.

### Keep documentation current

Documentation is part of completing a change. Review affected skill instructions,
references, examples, plugin READMEs, and the root README for changes to behavior,
usage, names, paths, configuration, or requirements. Update `AGENTS.md` when
repository workflows or its plugin summaries change. Remove stale instructions
and repair affected links rather than leaving contradictory guidance behind.

Keep canonical instructions in their owning skill or `AGENTS.md`; link to them
instead of duplicating workflow details. If no documentation change is needed,
say why in the PR description. `CLAUDE.md` must contain only `@AGENTS.md`.

## Commands

```bash
claude plugin validate .                # Validate marketplace structure
claude plugin validate plugins/<name>   # Validate a single plugin
codex plugin marketplace add .          # Smoke-test Codex marketplace discovery
bash scripts/validate-manifests.sh       # Validate both harness surfaces + skills
node scripts/privacy-scan --self-test    # Prove privacy detectors still fire
node scripts/privacy-scan                # Scan the tracked public tree
(cd plugins/bigboard && fnm exec npm run check) # Build and test BigBoard
```

## Adding a plugin

1. Create `plugins/<name>/` with a `.claude-plugin/plugin.json` manifest.
2. Add `.codex-plugin/plugin.json` for Codex.
3. Add skills as `skills/<skill-name>/SKILL.md` directories (per the
   [Agent Skills spec](https://agentskills.io/specification)).
4. Add entries to `.claude-plugin/marketplace.json` and
   `.agents/plugins/marketplace.json`.
5. Validate each harness surface where the CLI is available.

## Skill format

Each skill is a directory with a `SKILL.md` containing YAML frontmatter +
Markdown instructions:

- **Required frontmatter:** `name` (lowercase, hyphens, must match directory
  name), `description`.
- **Portable optional frontmatter:** `license`, `compatibility`, `metadata`,
  `allowed-tools`.
- **Harness metadata used here:** `argument-hint` and `user-invocable` may
  accompany the portable fields in the shared skill body. Keep behavior in the
  Markdown body rather than encoding workflow in those extensions.
- **Optional directories:** `scripts/`, `references/`, `assets/`.
- Keep `SKILL.md` under 500 lines; move detailed reference material to
  `references/`.

## Authoring references

Beyond the [spec](https://agentskills.io/specification), the
[agentskills/agentskills](https://github.com/agentskills/agentskills) repo has
deeper author-facing guidance:

- [Best practices](https://github.com/agentskills/agentskills/blob/main/docs/skill-creation/best-practices.mdx)
- [Optimizing descriptions](https://github.com/agentskills/agentskills/blob/main/docs/skill-creation/optimizing-descriptions.mdx) — description quality drives whether a skill gets triggered
- [Evaluating skills](https://github.com/agentskills/agentskills/blob/main/docs/skill-creation/evaluating-skills.mdx)
- [Using scripts](https://github.com/agentskills/agentskills/blob/main/docs/skill-creation/using-scripts.mdx)
- [Reference SDK](https://github.com/agentskills/agentskills/tree/main/skills-ref)

## Editing plugin behavior

When you change anything inside a plugin directory (`plugins/<name>/SKILL.md`,
files under `plugins/<name>/skills/`, scripts, hooks, references, assets),
bump `version` in **both** harness manifests in lockstep:

- `plugins/<name>/.claude-plugin/plugin.json`
- `plugins/<name>/.codex-plugin/plugin.json`

Use the same version string in both files. Claude Code's plugin cache keys
off `.claude-plugin/plugin.json`; Codex keys off `.codex-plugin/plugin.json`.
Without a bump on either side, installed copies keep serving the old skill
bodies after `/plugin update` (Claude) or a Codex marketplace refresh.

If a plugin gains a new harness manifest later, this rule extends to it —
keep all per-harness `plugin.json` versions identical for a given release.

BigBoard also has bundled runtime artifacts and package versions; follow its
[development instructions](plugins/bigboard/AGENTS.md) when changing that plugin.

README and LICENSE edits don't need a bump.

### Local validation (enable once per clone)

`scripts/validate-manifests.sh` is the single source of truth for the
manifest/version/frontmatter/distribution checks. Pass `--base <git-ref>` to
also require a version bump for every plugin whose behavior changed since that
ref. CI runs it; the in-repo
`.githooks/pre-push` runs it locally when any `plugins/`, `.claude-plugin/`,
`.agents/plugins/`, or harness-local skill files are in the push. Enable hooks
once per clone:

```bash
git config core.hooksPath .githooks
```

The hook catches mistakes before they leave your machine, but does not replace
the explicit validation and privacy commands required by the workflow above.

## Current plugins

- **memento** — Memory-base workflows (memento-config, compile, health-check,
  save, ama, followups). Six-skill core: idempotent setup/config,
  sources -> wiki -> AGENTS.md hot set compilation, read-only
  cache/provenance/privacy diagnostics, passive session capture, active
  LLM-driven interview, and queue review.
- **actuary** — Audit and evaluate Agent Skills against agentskills.io spec
  and authoring best practices. First skill: `skill-audit` (read-only L1/L2/L3
  layered report). Designed to grow with additional evaluator skills.
- **ostrich** — Deliberate context-break workflow (`head-in-sand`).
  Silently excludes the active work cluster, uses optional random domain
  prompts to widen a quality-ranked candidate pool, and delivers one coherent,
  self-contained five-to-ten-minute tangent. Learns broad preferences through a bounded
  ledger without retaining the work context that prompted the escape.

- **bigboard** — Activity charts commits or lines changed from configured local
  clones, with per-repository rhythm and most-changed areas. People groups
  commits by Git contributor. `explore` opens and discusses boards and
  summarizes activity in one call, and `configure` discovers clones and changes
  sources and per-board filters.
  See the [plugin guide](plugins/bigboard/README.md) and
  [plugin instructions](plugins/bigboard/AGENTS.md).
- **docent** — Narrated walkthrough videos that explain software
  (`walkthrough`). Three modes: a change walkthrough of a branch, pull request
  or release (before and after), a tour of a whole web app or CLI, and a deep
  dive into a backend or data pipeline. Runs the software locally, records
  browser, terminal, code, diagram and title-card scenes with Playwright,
  narrates with a local Kokoro voice, and assembles a captioned MP4 with
  ffmpeg. Node dependencies and voice models live in `~/.cache/docent`, not in
  the plugin folder. See the [plugin guide](plugins/docent/README.md).

## Portability rules

- Keep `SKILL.md` as the canonical workflow. Do not copy workflow details into
  harness manifests or install docs.
- Treat `CLAUDE.md` and `AGENTS.md` as harness-specific entrypoint files for
  the same conceptual context. In this repo, `AGENTS.md` is canonical and
  `CLAUDE.md` is a thin pointer to it.
- For Memento consumer repos, treat `AGENTS.md` as the canonical shared
  Memento context. `CLAUDE.md` should be a thin harness entrypoint that
  routes to it, not a duplicated copy of the same Memento state.
- Prefer generic wording in skills: "agent entrypoint" rather than only
  `CLAUDE.md`, unless the instruction is explicitly Claude-specific.
- Memento should use harness-native background-agent primitives where
  available and degrade cleanly when no delegation surface exists.
- Reuse packaged plugin icons through supported host metadata; keep rendering
  claims specific to observed hosts. See the [desktop icon guide](docs/icon-prompts.md#desktop-icon-surfaces)
  for shared skill assets and embedded MCP app artwork.

## Public-repo hygiene

This is a public marketplace repo. Examples and fixtures must use
unmistakably synthetic placeholders, never real private data. Run privacy
checks before pushing new content to remote.
