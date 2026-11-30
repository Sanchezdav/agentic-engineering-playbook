# `AGENTS.md` template

The contract an agent reads before it touches anything. Keep it **short** — this file is
loaded into every session, so every line costs context on every run. Aim for under 100 lines.
If a rule needs more than three lines, it belongs in a spec this file points at.

Replace everything in `<angle brackets>`. Delete sections that do not apply; an empty section
teaches an agent that sections are optional.

> Commentary blocks like this one explain *why* the section exists. Delete them in your copy.

---

```markdown
# <Project> — Agent Guide

<One sentence: what this is and who it is for.> Product spec: <path>. Technical spec:
<path> (**wins on conflict**).

## Stack
<Language and strictness> · <build/sync tooling> · <package manager> · <formatter> ·
<linter> · <type checker> · <test runner> · <any MCP servers>.

## Ownership
- <Which tree owns code.> Never edit <the other surface>'s copy directly.
- <What the other surface owns — a visual editor, a CMS, a design tool.> Find those objects
  via <the lookup mechanism: tags, ids, a manifest>, **never hard-coded paths**.
- <Anything a human must do manually after a change, e.g. publish, deploy, re-index.>

## Architecture
- <Entry points, and the lifecycle every module exposes.>
- <The trust boundary: what is authoritative, what is untrusted input, what must be validated.>
- <Single-writer rules: which module is the only one allowed to mutate a given piece of state.>
- <Where data lives vs. where logic lives, and which layer must stay dependency-free.>
- <How user-facing text is produced, if the project is localized.>

## Rules
- <The rule most often got wrong, stated as a correction of the common assumption, with a
  pointer to the measurement or decision that proves it.>
- <Error handling that is mandatory, e.g. retries around every network or storage call.>
- <Style constraints a linter cannot catch.>
- **Ask before:** <the irreversible actions — schema or data-store renames, deleting data,
  adding a paid product, adding a dependency.>
- <Comment policy.>

## Workflow
1. <Setup commands, in order.>
2. Implement → <format> → <lint> → <type check> → <test>.
3. <Smoke test, and what "working" means — e.g. zero console errors.>
4. <Commit granularity.>

## Agent skills
<Where issues live and how to reach them.> <Your triage label vocabulary.> <Where the
domain docs are.> Each with a pointer to a doc that holds the detail.
```

---

## Why each section is there

**"Wins on conflict".** Two specs will eventually disagree. Without a stated precedence the
agent either guesses or asks, and guessing is worse. One clause removes a whole class of
stalls.

**Ownership.** The failure this prevents is an agent editing the generated or synced copy of
a file instead of the source, which looks like it worked and is silently lost on the next
sync. Name the owner of every surface explicitly.

**"Never hard-coded paths".** An agent will happily hard-code the path it saw once. Naming
the lookup mechanism instead is what keeps generated code working after a human moves things.

**Single-writer rules.** State that only one module may mutate a given piece of state.
Agents distribute writes across call sites unless told not to; this is the cheapest
invariant to state and the most expensive to recover.

**A rule that corrects an assumption.** Rules that merely restate the obvious get ignored.
The valuable rule is the one that contradicts what the agent would otherwise assume — and it
needs a pointer to the evidence, or the next session argues with it.

**"Ask before".** The list of actions where being wrong is unrecoverable. Keep it short
enough to be read.

**Workflow as a numbered loop.** The agent needs a verification loop it can run itself.
Without one, you are the loop. See `docs/measurements/` for what this looks like in practice.
