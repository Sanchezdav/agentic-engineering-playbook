# ADR template

One page. One decision. The point of an ADR in an agent-driven project is not the rule — a
rule belongs in `AGENTS.md` — it is the **reason**. An agent that knows a rule but not why it
exists cannot tell when the rule has stopped applying, so it either breaks it for bad reasons
or defends it past its usefulness.

Number them sequentially and never renumber. Supersede, do not edit history.

```markdown
# <NNNN> — <the decision, as a statement, not a topic>

**Status:** <proposed | accepted | superseded by NNNN> (<link to the issue or PR>)

<Two or three sentences: what is now true. Written so someone can follow it without reading
the rest of the file.>

**Why:** <What was believed before, what was measured or discovered, and the gap between
them. Include the numbers if there are numbers — this paragraph is the whole value of the
document.>

**Consequence:**
- <What changes in the code or the process.>
- <A setting or value that moved, with its old and new value.>
- <A trap that follows from this decision, especially one that fails silently.>
- <What this does not change, if people are likely to over-apply it.>
```

## Notes

- **Title as a statement.** "0003 — The render budget is draw calls, not parts" can be
  understood from an index. "0003 — Performance" cannot.
- **The Why paragraph is the document.** If it only says "we chose X because it is better",
  the ADR is not worth the file. Name the prior belief and what corrected it.
- **Record decisions that were argued, not decisions that were obvious.** An ADR per library
  choice is noise.
- **Silent-failure traps belong in Consequence.** A dependency that quietly does nothing when
  a precondition is missing will cost someone a day; write it down where it will be read.

An example in this shape: [`docs/adr/0003-render-budget-example.md`](../docs/adr/0003-render-budget-example.md).
