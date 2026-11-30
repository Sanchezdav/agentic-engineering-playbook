# `GLOSSARY.md` template

A glossary in an agent-driven project is not documentation for newcomers. It is a
**navigation tool**: it fixes one word per concept so that an agent searching the codebase
finds everything, and so that generated code, issue titles, test names and commit messages
all use the same noun.

The `_Avoid_` line is the load-bearing part. Listing the synonyms the project must **not**
drift to is what stops an agent inventing a parallel vocabulary — and a parallel vocabulary
is how a codebase becomes unsearchable.

Keep it to concepts that are genuinely ambiguous or genuinely domain-specific. A glossary
that defines "user" is noise.

```markdown
# <Project>

<One sentence: what the project is, so a term can be read in context.>

## <Grouping — by subsystem, or by lifecycle stage>

**<Term>**:
<One or two sentences. Define it by what distinguishes it from its neighbours, not by
restating the word.>
_Avoid_: <the synonyms that must not be used for this>

**<Term>**:
<Definition.> <If the term only exists at a particular layer or lifecycle stage, say so —
that is usually the thing people get wrong.>
_Avoid_: <synonyms>

## Relationships

- A **<Term>** is a **<Term>** that <the qualifier that makes it distinct>
- A **<Term>** belongs to exactly one **<Term>**

## Flagged ambiguities

- <A word that was being used for two different things, and the resolution.> Resolved: <the
  term each thing now uses>. <The retired word> is no longer used as a domain term.
```

## Worked example, in a deliberately unrelated domain

```markdown
## Track

**Circuit**:
A closed track layout with a fixed start line, sector boundaries and a surface profile.
A Circuit is authored content; it never changes at runtime.
_Avoid_: track, course, map, level

**Sector**:
One of the timed subdivisions of a Circuit. Sector boundaries are the only places where a
split time is recorded.
_Avoid_: segment, section, split (a *split* is the time, not the place)

## Relationships

- A **Sector** belongs to exactly one **Circuit**
- A **Lap** is a traversal of every Sector of a Circuit in order
```

Note what the example does: it defines `Sector` by what makes it different from `Lap`, and it
uses `_Avoid_` to separate a place from a measurement — the exact confusion that would
otherwise produce two half-right implementations.

## How agents should consume it

See [`docs/agents/domain.md`](../docs/agents/domain.md): read the glossary **before**
exploring, use its term when naming anything, and treat a missing term as a signal — either
you are inventing language the project does not use, or there is a real gap worth recording.
