# Technical spec template

The document an agent consults when `AGENTS.md` is not specific enough. `AGENTS.md` holds
the rules; this holds the **structure and the numbers**. It is the document that wins on
conflict, so it must be the one that is kept current.

Unlike `AGENTS.md`, this file is *not* loaded every session — it is read on demand — so it
can be long. Make it skimmable with numbered sections an agent can be pointed at
("implement §7.3").

Replace `<angle brackets>`; delete what does not apply.

```markdown
# <Project> — Technical Spec

## 0. How to use this document
<State the precedence: which document wins on conflict.> Work <milestone by milestone>; do
not start a milestone until the previous one meets its Definition of Done.

## 1. Scope
<What this product is, in three or four sentences. What is explicitly out of scope — list
it, because an agent will otherwise helpfully build it.>

## 2. Platforms and constraints
<Target devices, input methods, orientations, minimum spec. The constraints that invalidate
a design, stated as numbers.>

## 3. Repository layout
<The tree, annotated. Which directories are generated, which are synced, which are
hand-authored.>

## 4. Ownership
<Which surface owns what, and how objects owned elsewhere are located.>

## 5. Module inventory
| Module | Milestone | Responsibility |
| --- | --- | --- |
| <Name> | <v0.1> | <One sentence. Name the state it is the sole writer of.> |

## 6. Boundaries and trust
<Every untrusted input, and what validates it.> <Rate limits.> <What the client may ask for
versus what it may assert.>

## 7. Data
<Schema, versioning, migration hook.> <The key format for each stored record.> <What must
never decrease, never be deleted, or never be recomputed.>

## 8. Mechanics / behaviours
<One numbered subsection per behaviour, each ending with its tunable values and where they
live — a constants module, not literals in code.>

## 9. Error handling and limits
<Which calls must be wrapped in retries.> <Budgets, quotas, and how to check them before
spending.>

## 10. Testing
<What is unit-tested, what is only smoke-tested, and what is checked by hand.> <The manual
checklist that goes in every PR description.>

## 11. Milestones
### <v0.1> — <name>
- [ ] <Deliverable, specific enough to be checked off by someone else.>
- **DoD:** <Observable conditions, in the user's terms. "A new user reaches <outcome> in
  under <n> seconds" beats "onboarding implemented".>
```

## Why this shape

**Numbered sections exist so issues can reference them.** "Implement §7.3" is a complete
brief; "implement the backpack" is not. This is the single highest-leverage property of the
document in an agent workflow.

**A Definition of Done in observable terms is the only defence against a confident agent.**
A checklist of implementation tasks can be fully ticked while the feature does not work. A
DoD written as "a new user reaches X in under N seconds" cannot.

**List what is out of scope.** An agent with spare capacity and an under-specified scope
builds adjacent features. Out-of-scope lines cost one line each and prevent that.

**Name the sole writer of every piece of mutable state** in the module inventory, not in
prose. It is the invariant most often violated by generated code.

**Put every tunable value in a named constants module** and say so here. Magic numbers
scattered by an agent across twenty files cannot be rebalanced later.
