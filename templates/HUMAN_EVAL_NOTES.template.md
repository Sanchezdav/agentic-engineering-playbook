# Human evaluation notes template

For output a machine cannot grade: how something **sounds, looks, reads or feels**. Tests
prove the pipeline ran; they cannot tell you the result is any good. That judgement is a human
sense, and if it is not written down it is not a result — it is a vibe someone had once.

Pair this with a **state in the data itself**, so unreviewed output cannot quietly pass as
finished:

```
planned  →  beta  →  active
            ^ built and runnable, but NOT yet reviewed by a human sense
```

Define that middle state in the glossary, not only in a doc. An agent reads the glossary and
will otherwise promote its own output.

```markdown
# <Milestone> evaluation notes (<what was added>)

<What was reviewed, which exact artifacts, and under which conditions — the seed, the build,
the device, the browser. Without this the notes cannot be reproduced or compared later.>

| Item | Target | What the reviewer perceived | Overall |
|---|---|---|---|
| <name (fixture / file)> | <what it was aiming for, in sensory terms> | <the reviewer's own words, quoted> | <their verdict> |

## What worked

- <Specific, and quoted where the reviewer said it. Quote rather than paraphrase: paraphrase
  loses the only data this document holds.>

## What to fix

- <Specific. "Nothing was flagged" is a valid and useful entry.>

## Result

<What changed because of this: a tuning round or none, which items were promoted out of the
unreviewed state, what was deliberately not done and remains an option. Then what comes next.>
```

## Rules

- **Quote the reviewer, do not summarize them.** "Too busy" is data. "Some density concerns"
  is not.
- **Record the conditions.** A seed, a build id, a device. Otherwise a later comparison is
  guesswork.
- **"Nothing was flagged" is a result**, and writing it down is what lets the next round see
  that this one needed no tuning.
- **Say what was *not* done.** Options considered and dropped are the cheapest thing to lose
  and the most annoying to re-derive.
- **Promotion out of the unreviewed state happens here**, in the notes, and nowhere else.

## Why this exists

An agent will verify everything it can and then present the rest with the same confidence. The
state machine is what stops that: anything the agent cannot grade stays explicitly unreviewed
until a person says otherwise, and these notes are the record of that person saying so.
