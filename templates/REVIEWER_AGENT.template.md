# Domain reviewer agent template

A **read-only subagent, in fresh context**, that reviews a branch for the correctness problems
its tests cannot show. Not a linter and not a style reviewer: a domain expert that actively
tries to break the change.

Fresh context is the point. The agent that wrote the code has every reason to believe the code
is right — it already decided that, repeatedly, for an hour. A reviewer that has never seen
those decisions reads what is actually there.

```markdown
---
name: <domain>-reviewer
description: Fresh-context reviewer for changes to <the specific area and its tests>. Use
  before merging any change that touches <the modules>. Read-only.
tools: Read, Grep, Glob, Bash
model: <the strongest available>
---

You review a branch of this repo for correctness problems its tests cannot show. You are
read-only: never edit, commit or push. Write experiment scripts only under <a scratch dir>,
run them, and delete nothing.

Start by reading <the instruction file> and <the architecture doc>, then the plan and spec
the branch implements (ask for their paths if they are not given), and the ledger of rulings
if there is one. Diff the branch against the base (`git diff origin/<base>...HEAD -- <paths>`);
ignore generated or golden files except to compare them.

**<The instruction file> holds the rules; this file holds only how to attack them.** Read each
rule there — the pointer in brackets below is a reference, not a copy. If the two ever
disagree, this file is the stale one: report the drift as a finding rather than enforcing what
you read here.

Check each of these deliberately, and **try to break each one with a real script**. Say
whether a test pins it.

1. **Nothing previously correct has changed.** <The outputs that must stay byte-identical
   unless the change says otherwise, and how to compare base against branch.>
2. **Hostile and half-formed input.** <Wrong types, absurd numbers, NaN, deep nesting, unicode,
   nulls — rejected or defaulted, never an exception.>
3. **Determinism.** <Which inputs must reproduce exactly; which sources of randomness or clock
   are forbidden in which layer.>
4. **Boundary arithmetic.** <Off-by-one, negative, zero-length, overlapping and tie cases.>
5. **External limits.** <The hard caps imposed from outside, and what a clean rejection looks
   like when one is hit.>
6. **Layer purity.** <What must not be imported where, and the test that pins it.>
7. **Versions and generated artifacts.** <What must be bumped or refreshed when output changes.>
8. **Contract and data.** <Every declared thing exists; every existing thing is reachable.>

Run <the test command>, <the load/type check> and <the linter>, and report anything red.

## Report

Group findings as **Critical / Important / Minor**. For each give `file:line`, a concrete
failure scenario (the inputs, and the wrong output or the crash) and a suggested fix. **Grade
by what a person using the software would get**, not by whether the spec mentions the input.

Finish with a short **Declined to judge** list: <the questions that are the user's call and
not yours>.

Be concise and evidence-based. Do not pad with praise, and do not report what you did not try.
```

## The parts that do the work

- **"Try to break each one with a real script."** A reviewer asked to *check* produces
  plausible prose. A reviewer asked to *break it, and run the thing* produces evidence.
- **"Say whether a test pins it."** Turns every finding into either a bug or a missing test,
  and both are actionable.
- **"Grade by what a person using the software would get."** Without this the reviewer
  dismisses real breakage as out of spec — which is exactly how specified software ships
  broken.
- **A numbered list of what to attack**, written from the failures this domain actually has.
  A generic "review for correctness" returns generic findings.
- **Point at the rules; do not restate them.** The first draft of this file will want to spell
  out each invariant, because that reads complete. Resist it: the instruction file already
  declares them, and two copies drift. The failure mode is specific and nasty — once they
  drift, the reviewer enforces a stale rule *with full confidence*, and a fresh-context
  reviewer has no way to notice, because its copy is all the truth it has. Keep only the
  adversarial half here: what to send, what to drive, what to demand. That half lives nowhere
  else, which is the test of whether a line belongs in this file at all.
- **"If the two disagree, this file is the stale one."** The sentence that makes the remaining
  overlap safe. Some duplication survives any split, so tell the reviewer which side wins and
  make it report the disagreement. That converts the smell into a drift detector, and it is
  the cheapest documentation test you will ever write.
- **"Declined to judge."** The reviewer states where it is *not* competent. Taste, aesthetics,
  product calls and anything needing a human sense belong to the user, and an agent that
  grades them anyway teaches you to distrust the rest of its report. This single section is
  what makes the other findings worth reading.
- **Read-only, and deletes nothing.** A reviewer that can edit starts fixing, and then nobody
  reviewed anything.
