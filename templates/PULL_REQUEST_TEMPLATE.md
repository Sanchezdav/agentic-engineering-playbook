Closes #<!-- issue number; "Relates to #N" if it doesn't close it; delete the line if there's no issue -->

## What changed

<!-- Bullets, not prose. Name the module or file that owns each change, in bold, and carry the
     non-obvious *why*: the constant that came from a measurement, the glyph that had to be
     swapped because the platform does not render it, the seam that already existed. That is
     the part a diff cannot show, and it is the only part of this section worth writing. -->

-

## Checks

<!-- The project's verification loop, by name, with its result. A tally ("214/214, 12 new")
     rather than "tests pass". Name any pre-existing noise you are not responsible for, so the
     next reader does not re-investigate it. -->

-

## Evidence

<!-- Only when the change makes a claim a reader cannot check from the diff: placement,
     performance, layout, balance, anything measured. A table beats a sentence. State what the
     sweep covered and under what conditions — device, viewport, seed, how many trials.
     Delete this section when the diff and the tests already speak for themselves. -->

## Not done

<!-- Keep this section, and keep it honest. What the acceptance criteria still ask for, what
     could not be verified here and why, and any follow-up that belongs to another issue.
     Write "Nothing outstanding." rather than deleting the heading: deleting it is exactly how
     the habit dies, and this is the section reviewers come to trust first. -->

## Docs

- [ ] `<instruction file>`, `<README>`, `<architecture doc>` and `<glossary>` are up to date
      with anything this PR changed (or none of them needed it)
- [ ] A decision that constrains future work has a record in `<decisions dir>` (or this PR made none)

<!-- ## Note
     Optional: a judgement call you deliberately left in, and why it is acceptable for now. -->

<!-- ## Merge danger
     Optional, for anything touching persisted data, a public interface or a shared seam.
     **Door:** one-way (data written, product created, key changed) or two-way.
     **Blast radius:** which systems can regress if this is wrong. -->

---

**Do not adopt this shape as given.** Read back your own last ten merged pull requests and keep
what you already do — the sections you reach for unprompted are the ones that survive, and an
invented template gets gutted by the third PR. The shape above is what that exercise produced
on one real project; yours will differ, and yours is the right one.
