# Product spec template

The "what and why" document — the one the technical spec defers to for intent and overrides
on nothing. An agent reads this to understand *what the thing is for*, which is what lets it
make a sensible choice when the technical spec is silent.

Keep intent here and implementation in the technical spec. When this document starts naming
modules, the split has failed.

```markdown
# <Project> — Product Design

## 1. The pitch
<Two sentences a stranger understands. No jargon, no technology.>

## 2. Audience
<Who this is for, specifically — age, context, device, attention span, prior knowledge.>
<What they cannot be assumed to do: read, type, wait, understand a tutorial.>

## 3. The core loop
<The shortest honest description of what someone does, over and over, and why it is
satisfying. If this takes more than four steps, the loop is not identified yet.>

## 4. First session
<Minute by minute, what happens the first time. The first <n> seconds, named explicitly.>
<What is guaranteed never to go wrong on a first attempt — the first interaction should not
be able to fail or come up empty.>
<The nudge: what happens if the user does nothing for <n> seconds.>

## 5. Progression and economy
<What accumulates. What is spendable and what is permanent.> <What must never decrease, and
why.> <What the user is saving up for, at each stage.>

## 6. Content inventory
<The things there are, as a table, with the one or two values that make each distinct.>
<Where the real numbers live — a data module, not this document.>

## 7. Feedback and legibility
<How the user knows something happened: sound, motion, number, card, message.> <Every
failure state and the exact words shown — including "nothing to do here" cases.>

## 8. Social and competitive
<What is shared, what is compared, what is private.> <What a new user sees before they have
anything to compare.>

## 9. Roadmap
<Ordered list of releases, each a sentence of user-visible value, not a list of features.>

## 10. Out of scope
<Everything deliberately not being built, with one clause each on why.>

## 11. Open questions
<Decisions not yet made, each with its options. This section is how the document stays
honest; an empty one usually means the questions were answered implicitly.>
```

## Why this shape

**"Out of scope" and "Open questions" are the two sections people delete, and they are the
two that matter most in an agent workflow.** An under-specified scope is an invitation; an
open question left implicit gets silently decided by whoever picks up the next ticket.

**Audience as a list of things that cannot be assumed** is more useful than a persona.
"Cannot be assumed to read" generates a different interface than "ages 6–12".

**The first-session section earns its length.** It is the only part of a product every single
user experiences, and the part most likely to be built last and worst.

**Keep real numbers out of this document.** Point at the data module that holds them. Two
copies of a balance table will diverge, and the agent will read the wrong one.
