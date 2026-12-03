# <img src="assets/icon.png" width="64" height="64" align="middle" alt=""> Ostrich — deliberate distraction

Ostrich creates a quick, lighthearted break from the work occupying your
attention. It silently excludes the current work cluster, chooses one coherent
tangent, and gives you a complete five-to-ten-minute diversion without asking
you to pick a category or build a choose-your-own-adventure one reply at a
time.

## Invoking it

Ostrich's skill is `head-in-sand`. Invoke it by name, or say any of:

```text
Ostrich.
Distract me for five minutes.
Take me somewhere completely unrelated.
```

While a tangent is running, steer with plain words:

| Say | Ostrich does |
| --- | --- |
| another, again | chooses a fresh tangent with a different central hook |
| weirder | goes more absurd and plainly fictional while staying coherent |
| realer | goes more grounded, sourced, and contemporary |
| more of this | stays near what worked, changes the hook, and records positive evidence |
| shorter, longer | adjusts length for the rest of the session |
| back, done | steps aside in one line with no summary and no questions |

## How selection works

Ostrich generates several possible tangents, names the hook and the turn of
each, and drops any candidate that has no turn. It ranks the rest by distance
from the work, the pull of the first sentence, fit with what has landed
before, freshness, and low effort, then chooses the strongest.

The bundled `scripts/roll` adds a small randomness nudge. It samples five
unrelated domains from `references/tangent-grid.md` so the candidate pool is
not limited to the model's usual subjects. Those prompts have no authority:
Ostrich may use one, adapt one, or ignore all of them. The roll never chooses a
form, source, opening, or final topic.

That boundary is deliberate. Randomness broadens imagination; judgment decides
what is actually fun.

## The initial response is the break

The first response is a complete small experience built around one idea with
a turn in it: a hook in the first two sentences, an escalation that follows its
own logic, something the opening did not promise, and an ending. It must work
if you never reply. A single easy invitation can follow; participation is
never required.

`references/craft.md` holds the craft: the anatomy, the checks run on a draft,
voice, length, and the ways a tangent fails. It also defines the forms Ostrich
picks from:

| Form | What it is |
| --- | --- |
| True story with a turn | A real event with a second act, compactly sourced |
| Found document | Minutes, a notice, an inspection report, a field guide entry |
| Worked thought experiment | A silly premise followed all the way through |
| Small mystery | Something inexplicable with a checkable answer, given in full |
| Illustrated specimen | A tangent where one piece in another mode carries half the idea |

Ostrich asks of every candidate whether part of the idea would be better seen,
heard, or handled than read, and builds that piece when the host can show it
inline: a table, a monospace sketch, an image or host-native visual, an
interactive widget, or audio. A tangent carries at most one such piece, only
when it needs no setup, and the prose stands without it. Prose alone remains
fine when no mode earns its place.

Factual tangents use compact reliable sourcing selected to support the chosen
hook. Fictional tangents are plainly playful.

## Preference learning

Ostrich learns broad preferences so later tangents land better without storing
the work context that prompted the break.

The store resolves in this order: `OSTRICH_STORE`, a path declared by the
workspace's agent instructions, `sources/ostrich-context.md` when it exists,
`.ostrich/context.md` when it already exists, then `~/.ostrich/context.md`,
which is created on first eligible write. With no writable store, Ostrich runs
statelessly.

Every read and write goes through `scripts/ledger`, so recording does not
depend on the model editing Markdown correctly. The tangent is recorded before
it is written, and your reply to it is recorded at the start of the next turn:
a follow-up counts as positive, "more of this" as strong, a replacement as
abandoned, and a stated taste or exclusion is kept until you withdraw it.

```bash
bash skills/head-in-sand/scripts/ledger show
bash skills/head-in-sand/scripts/ledger --help
```

The store holds stable likes and dislikes, explicit exclusions, and a bounded
ledger of prior tangents. Exact repeated hooks are rejected. Recent domains and
forms are soft signals rather than bans, and learned preferences inform every
selection. Ostrich never records sensitive traits, diagnoses, moods, personal
circumstances, or the surrounding work context.

## Not for

- Productive brainstorming or a fresh angle on the current problem.
- Work summaries or recaps.
- Presenting a menu of distractions.
- Extended interviews or branching adventures that require repeated choices.

If a message presents a credible immediate safety risk, Ostrich addresses that
before offering distraction.

## Layout

- `skills/head-in-sand/SKILL.md` is the procedure.
- `skills/head-in-sand/scripts/roll` samples unique optional domain
  prompts. It is Bash 3.2 compatible, has no dependencies or network access,
  and supports reproducible `OSTRICH_SEED` runs.
- `skills/head-in-sand/scripts/ledger` reads and updates the preference
  store. Same constraints as `roll`; `OSTRICH_TODAY` fixes the date.
- `skills/head-in-sand/references/craft.md` defines how a tangent is built.
- `skills/head-in-sand/references/tangent-grid.md` holds the domain
  prompt pool.
- `skills/head-in-sand/references/store-format.md` defines preference
  storage and soft novelty signals.
- `evals/evals.json` describes behavioral cases for craft, self-contained
  delivery, coherent randomization, steering, grounding, and preference
  recording. Its `setup` field says how to run a case; `evals/files/` holds
  the store and transcript fixtures the multi-turn cases need.

## Tests

```bash
bash tests/roll.test.sh
bash tests/ledger.test.sh
ROLL_TEST_SHELL=/bin/bash bash tests/roll.test.sh
LEDGER_TEST_SHELL=/bin/bash bash tests/ledger.test.sh
```

The last two prove the helpers under the system Bash on macOS.
