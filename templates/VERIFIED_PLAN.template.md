# Verified plan template

**A plan that has never run hides its mistakes until execution.** This is a plan whose code
has already been written and run once, in a throwaway copy, before a single task is executed
for real — then regenerated *from* those verified files, then replayed on a clean checkout to
prove it still applies.

It costs a prototype pass. It buys: external limits discovered before they break a design,
missing directories, tasks that depend on something from a later task, and expected test
counts that are real rather than hoped for. Those are failures that otherwise surface
mid-execution, when the context holding the plan is already half spent.

Use it for anything risky or multi-file. Skip it for a one-file change.

## 1. Prototype in a scratch copy

```bash
SCRATCH=<scratch dir>/proto
rsync -a --exclude .git --exclude node_modules --exclude tmp --exclude log ./ "$SCRATCH"/
```

Build the **whole** change there, tests first, until the suite, the linter and the type or
load check all pass. Do not write the plan from memory of what you intend to build.

While here, hunt the unknowns specifically: limits imposed by anything external, names that
must already exist, ordering between tasks, directories that must be created first.

## 2. Cut the work into tasks that each end green

Each task: tests first (watch them fail), then implementation, then one commit. **A task may
only use things introduced by an earlier task.** Shared test fixtures go in the first task
that needs them and are extended later.

## 3. Generate the plan from the verified files

Write it to `<plans dir>/YYYY-MM-DD-<topic>.md` in a shape a script can replay:

- **A new file** — the line ``New file `path`:`` followed by a fenced code block.
- **A change to an existing file** — a fenced `bash` block containing
  `git apply --whitespace=nowarn <<'PATCH'` … `PATCH` with a unified diff
  (`--- a/path` / `+++ b/path`). Produce it with `git diff` or a diff library, **never by hand**.
- **A test step** — ``Run: `<test command> <files>` `` and on the next line
  `Expected: <the exact tally that command printed>` — the red state first, then the green one.
- **A step that regenerates golden files** — a line beginning with the environment variable
  that updates them.

Generate this by script from the stages you actually ran (before-tests, after-tests,
after-implementation): that is what makes the counts exact and the diffs real. A diff-based
plan is also far shorter to review than one that pastes whole files.

## 4. Replay on a clean checkout

```bash
mkdir /tmp/replay && git archive <base-commit> | tar -x -C /tmp/replay
<replay script> <plan path> /tmp/replay
```

The replay applies every file and patch in order, runs each `Run:` command, and compares the
result against the next `Expected:` line. It must end with **`REPLAY OK`**. When it does not,
**fix the plan, not the replay**, and run it again.

## 5. Then execute

Hand the plan to whoever executes it — you, or subagents. Apply the plan's own blocks, so what
runs is exactly what the plan says, and **record every deviation as a ruling** in the plan
itself. Finish with a fresh-context review (see `REVIEWER_AGENT.template.md`) and fix anything
it grades Important, tests first.

## Why this works

The expensive failure in agent-driven work is not a wrong line of code — it is a *plan* that
is wrong in its third task, discovered in the thirtieth minute. Verification moves that
failure to the cheapest possible moment, and the replay step keeps the plan honest after the
base branch moves underneath it.

The machine-readable shape matters as much as the prototype. A plan written in prose is
re-interpreted by whoever executes it; a plan made of patches and expected tallies is applied.
