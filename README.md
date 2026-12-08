# Agentic Engineering Playbook

Templates and worked examples for governing AI agents on a real codebase: the instruction
contract an agent reads before it touches anything, the specs it defers to, the glossary that
keeps it from inventing vocabulary, the decision records that tell it *why* a rule exists, and
the review and evaluation steps that catch what tests cannot.

These come out of **several projects built this way** by one person with heavy agent
assistance — among them a game currently in development and not released publicly. **None of
those projects' own documents are here.** What is here is the part that transfers: the shape
of each document, why each section earns its place, and the failure it prevents. Fill the
templates with your own domain.

One warning about doing that, learned the slow way. **Where your project already has a history,
derive the document from that history rather than from the template.** Before writing a pull
request template, read back your own last ten merged pull requests; the sections you reach for
unprompted are the ones that will survive, and an invented template gets gutted by the third PR.
The same goes for a reviewer's checklist, which should come from the failures your project has
actually had. A template is a prompt for that exercise, not a substitute for it.

## The chain

The templates are not a pile. They are the stages of one loop, and most of the value is in the
handoffs between them:

```
decision map  →  spec  →  verified plan  →  execute  →  fresh-context review  →  human eval
(questions,      (what     (a plan whose    (apply      (a read-only domain      (what a
 resolved one     and       code already     the plan's   reviewer that tries      machine
 at a time,       why)      ran, replayed    own blocks,  to break it, and says    cannot
 before any                 on a clean       record       where it declines to     grade)
 building)                  checkout)        rulings)     judge)
```

Each stage exists because the one before it cannot catch a particular class of failure. A spec
cannot catch a plan whose third task depends on something from the fifth. A plan cannot catch
what the tests do not assert. Tests cannot catch whether the result is any good.

## Templates

| Template | What it governs |
| :--- | :--- |
| [`AGENTS.md`](templates/AGENTS.template.md) | The contract, loaded every session. Under 100 lines, because every line costs context on every run. Covers precedence between specs, ownership of each surface, single-writer rules, and the verification loop. |
| [`TECHNICAL_SPEC`](templates/TECHNICAL_SPEC.template.md) | The structure and the numbers, read on demand. Numbered sections so an issue can say "implement §7.3" and be a complete brief. |
| [`PRODUCT_SPEC`](templates/PRODUCT_SPEC.template.md) | Intent, audience, the core loop, the first session — and the two sections everyone deletes: out of scope, and open questions. |
| [`GLOSSARY`](templates/GLOSSARY.template.md) | Domain language as a navigation tool. The `_Avoid_` line is the load-bearing part: naming the synonyms that must **not** be used is what stops an agent building a parallel vocabulary. |
| [`ADR`](templates/ADR.template.md) | One page per decision. The rule belongs in `AGENTS.md`; this holds the *reason*, without which an agent cannot tell when a rule has stopped applying. |
| [`SKILL`](templates/SKILL.template.md) | A procedure an agent loads instead of improvising one. The `description` is the retrieval mechanism — write it as a trigger in the user's own words, not as a summary — and the rule that earns its place is naming what must never be invented. |
| [`VERIFIED_PLAN`](templates/VERIFIED_PLAN.template.md) | A plan whose code **has already run**. Prototype in a scratch copy, generate the plan from the verified files as patches plus the exact test tallies, then replay it on a clean checkout until it ends `REPLAY OK` — before executing a single task. The expensive failure in agent work is not a wrong line; it is a plan that is wrong in its third task, found in the thirtieth minute. |
| [`HUMAN_EVAL_NOTES`](templates/HUMAN_EVAL_NOTES.template.md) | For output a machine cannot grade — how it sounds, looks, reads or feels. Pairs with a state in the data itself (`planned → beta → active`, where **beta means built but not yet reviewed by a human sense**), so unreviewed output cannot quietly pass as finished. |
| [`REVIEWER_AGENT`](templates/REVIEWER_AGENT.template.md) | A read-only subagent in fresh context that tries to **break** the change, grades findings Critical/Important/Minor with a concrete failure scenario, and ends with a **Declined to judge** list naming where it is not competent. That last section is what makes the rest of the report trustworthy. |
| [`PULL_REQUEST_TEMPLATE`](templates/PULL_REQUEST_TEMPLATE.md) | Three lines, one checkbox: are the agent-facing docs still true after this change? It is the only mechanism that reliably stops them rotting. |
| [`EDITOR_CONVENTIONS`](templates/EDITOR_CONVENTIONS.template.md) | For any project where a visual editor owns part of the product and the repo owns the code. Includes why a validator is not optional: editor-owned content never appears in a diff, so it gets no review. |

## How agents consume all of this

Three short docs, used literally in the project they came from:

- [`docs/agents/domain.md`](docs/agents/domain.md) — read the glossary and the ADRs **before**
  exploring, use the glossary's term when naming anything, and **proceed silently** when those
  documents are absent. That last instruction matters: an agent that nags about missing
  process is worse than one that just gets on with it.
- [`docs/agents/issue-tracker.md`](docs/agents/issue-tracker.md) — issues as the unit of agent
  work, in `gh` commands. Includes wayfinding: a map issue, decision tickets as children,
  native issue dependencies as the blocking edge, and a frontier query for what is workable now.
- [`docs/agents/triage-labels.md`](docs/agents/triage-labels.md) — one indirection file mapping
  canonical triage roles onto whatever label strings a tracker actually uses.
- [`docs/patterns/hooks.md`](docs/patterns/hooks.md) — the chores an agent should never have to
  remember. Anything mechanical that would otherwise be an *instruction* belongs in a hook
  instead: an instruction costs context on every run and is followed most of the time; a hook
  costs nothing and is followed every time. Includes the worktree-bootstrap hook, which is the
  highest-value one in any parallel-agent setup, because its absence produces failures that
  look like real bugs.

## Worked examples

Domain removed; kept for the shape of the argument and the measured numbers.

- [ADR 0003 — the render budget is draw calls, not parts](docs/adr/0003-render-budget-example.md)
  and the [measurement writeup](docs/measurements/render-budget.md) behind it. The build had
  been sized against a part count that called 9–11k parts "the limit". Measured with
  `SceneAnalysisService`, the real map is **13,145 parts drawing in 7–23 draw calls and
  ~110k triangles** — roughly **2% of the draw-call budget**, because the engine batches static
  parts that share a material. In the same pass, shadows turned out to be **34 of one view's 53
  draw calls**.
- [ADR 0001 — partial sync: code only](docs/adr/0001-partial-sync-example.md) — versioning the
  code while a visual editor keeps the binary content.

## Deliberately not here

No game source, no product or design documents, no art, no domain vocabulary, no asset or
data-store names. The templates are written to be filled with your domain, not to describe
mine.

## Licence

[MIT](LICENSE). Take the patterns.
