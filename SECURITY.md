# Security

Toolshed distributes Agent Skills plugins to Claude Code and Codex. Skills
ship as Markdown plus optional Bash, Node.js and Python scripts that execute on
the user's machine when the plugin is installed and a skill is invoked.

## What runs on your machine

- `plugins/<name>/skills/<skill>/SKILL.md` is markdown read by the agent —
  no execution.
- `plugins/<name>/skills/<skill>/scripts/` and
  `plugins/<name>/skills/_shared/scripts/` may contain Bash, Node.js or Python
  programs that the agent invokes. Outside Docent the Node.js programs are
  dependency-free. Read them before installing a plugin.
- `plugins/memento/` reads and writes files inside the resolved Memento
  root and may invoke `git` against that root.
- `plugins/actuary/` is read-only by design; it reads skill files and may use
  local shell utilities to measure or grep them.
- `plugins/ostrich/` runs a Bash helper that samples prompts from a bundled
  list, and keeps a preference ledger at `~/.ostrich/context.md` unless
  another store location is configured.
- `plugins/docent/` runs Node.js, Python and Bash programs with third-party
  dependencies. It starts the software being explained, drives a headless
  Chromium with Playwright, and runs ffmpeg. Its `setup.sh` installs Node
  packages from npm and a Chromium build, and the first narrated build has
  `uv` install Python packages and downloads the Kokoro voice model from a
  GitHub release. These go in `~/.cache/docent`, not the plugin folder.

Apart from the Docent installs and downloads above, bundled helper scripts do
not make network requests on their own. Skill
workflows can direct the host agent to use tools it already has (for example,
`gh`, `curl`, or a web tool); review the skill instructions and allowed tools
before invoking one.

## Reporting issues

For non-sensitive issues, open a GitHub issue at
<https://github.com/richhaase/toolshed/issues>. For anything that warrants
private disclosure, reach the maintainer via the contact info on
<https://github.com/richhaase>.
