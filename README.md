# Agentic Engineering Playbook

The method files from a real project built with AI agents: the instructions, the triage
vocabulary, the architecture decisions and the glossary that an agent actually reads before
it touches anything.

This is an extract, not a product. The project it came from is **Bug Master** — a Roblox
collection game for kids 6–12, built by one person with heavy agent assistance, published as
[Bugs Hunter](https://www.roblox.com/games/111343314580727/Bugs-Hunter). The game's source
stays private. What is here is the part that transfers: how the work is governed.

## What's in here

| File | What it is |
| :--- | :--- |
| [`AGENTS.md`](AGENTS.md) | The contract. 2.8 KB that governs every agent session — stack, ownership boundaries, hard rules, workflow. It names which spec wins when two specs disagree, because eventually they do. |
| [`GLOSSARY.md`](GLOSSARY.md) | Domain language as a navigation tool. An agent that drifts to synonyms gets lost; a term defined once stops the drift. |
| [`docs/agents/domain.md`](docs/agents/domain.md) | How an agent should consume the domain docs before exploring — including the instruction to **proceed silently** when they are absent, so the agent never nags about missing process. |
| [`docs/agents/issue-tracker.md`](docs/agents/issue-tracker.md) | Issues as the unit of agent work, in `gh` commands. Includes wayfinding operations: a map issue, decision tickets as children, native GitHub issue dependencies as the blocking edge, and a frontier query to pick what is workable now. |
| [`docs/agents/triage-labels.md`](docs/agents/triage-labels.md) | One indirection file mapping canonical triage roles onto this tracker's real label strings. Small, and the reason skills and tracker stay honest with each other. |
| [`docs/adr/`](docs/adr/) | Three architecture decisions, one page each: Status, Why, Consequence. An agent that knows a rule but not its reason cannot tell when the rule stops applying. |
| [`docs/art/performance.md`](docs/art/performance.md) | The measurement writeup behind ADR 0003. |
| [`docs/STUDIO_CONVENTIONS.md`](docs/STUDIO_CONVENTIONS.md) | How a code repo and a visual editor split ownership without hard-coded paths. |
| [`skills/`](skills/) | Two small authored skills: same-day fragment capture, and drafting a post from repo evidence. |

## The decision worth reading first

[ADR 0003 — the render budget is draw calls, not parts](docs/adr/0003-render-budget.md).

The build had been sized against a part count that called 9–11k parts "the limit". Measured
with `SceneAnalysisService`, the real map is **13,145 parts drawing in 7–23 draw calls and
~110k triangles** — roughly **2% of the draw-call budget**. The engine batches static parts
sharing a material, so a brick-built world costs far less to draw than its part count
suggests. Sizing the map by parts would have thinned the woods for nothing.

In the same pass: shadows accounted for **34 of one plaza view's 53 draw calls**.

## Deliberately not here

Game source, product and game-design specs, art assets, localization strings, and anything
that would let someone clone the game. A few relative links inside these files therefore
point at documents that stay private and will not resolve.

These files are mirrored from the private repo by [`tools/mirror.sh`](tools/mirror.sh), a
whitelist copy — never a wholesale one.

## Licence

[MIT](LICENSE). Take the patterns.
