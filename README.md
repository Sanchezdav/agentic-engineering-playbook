# Agentic Engineering Playbook

Templates and worked examples for governing AI agents on a real codebase: the instruction
contract an agent reads before it touches anything, the specs it defers to, the glossary that
keeps it from inventing vocabulary, and the decision records that tell it *why* a rule exists.

These come out of a Roblox game currently in development — built by one person with heavy
agent assistance, not yet released publicly. **The game's own documents are not here.** What
is here is the part that transfers: the shape of each document, why each section earns its
place, and the failure it prevents. Fill the templates with your own domain.

## Templates

| Template | What it governs |
| :--- | :--- |
| [`AGENTS.md`](templates/AGENTS.template.md) | The contract, loaded every session. Under 100 lines, because every line costs context on every run. Covers precedence between specs, ownership of each surface, single-writer rules, and the verification loop. |
| [`TECHNICAL_SPEC`](templates/TECHNICAL_SPEC.template.md) | The structure and the numbers, read on demand. Numbered sections so an issue can say "implement §7.3" and be a complete brief. |
| [`PRODUCT_SPEC`](templates/PRODUCT_SPEC.template.md) | Intent, audience, the core loop, the first session — and the two sections everyone deletes: out of scope, and open questions. |
| [`GLOSSARY`](templates/GLOSSARY.template.md) | Domain language as a navigation tool. The `_Avoid_` line is the load-bearing part: naming the synonyms that must **not** be used is what stops an agent building a parallel vocabulary. |
| [`ADR`](templates/ADR.template.md) | One page per decision. The rule belongs in `AGENTS.md`; this holds the *reason*, without which an agent cannot tell when a rule has stopped applying. |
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

## Skills

Two small authored skills: [same-day fragment capture](skills/fragment/SKILL.md), and
[drafting a post from repository evidence](skills/post/SKILL.md) with explicit rules against
inventing a number or inventing the author's own experience.

## Deliberately not here

No game source, no product or design documents, no art, no domain vocabulary, no asset or
data-store names. [`tools/mirror.sh`](tools/mirror.sh) copies only a whitelist of generic
method files and **fails if a term from its deny-list appears anywhere in the tree**, so the
domain cannot leak back in later.

## Licence

[MIT](LICENSE). Take the patterns.
