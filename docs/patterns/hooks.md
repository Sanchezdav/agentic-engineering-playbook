# Hooks: the chores an agent should never have to remember

A hook runs a command automatically on a tool event. Anything mechanical that an agent would
otherwise be *instructed* to remember belongs here instead — every line of instruction costs
context on every run, and is followed only most of the time. A hook is followed every time and
costs nothing.

Two that earn their place in almost any repo.

## After an edit: format, and regenerate what derives from the file

Match on the edit tools, read the changed path from the hook's JSON payload, and act on it by
extension or location:

```jsonc
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "jq -r '.tool_response.filePath // .tool_input.file_path' | { read -r f; case \"$f\" in *.<ext>) (cd \"$(git rev-parse --show-toplevel)\" && <formatter> -a \"$f\" >/dev/null 2>&1) ;; esac; } || true",
            "statusMessage": "Autoformatting..."
          },
          {
            "type": "command",
            "command": "jq -r '.tool_response.filePath // .tool_input.file_path' | { read -r f; case \"$f\" in *<the source of truth file>) (cd \"$(git rev-parse --show-toplevel)\" && <regenerate command> >/dev/null 2>&1) ;; esac; } || true",
            "statusMessage": "Regenerating derived files..."
          }
        ]
      }
    ]
  }
}
```

The second one is the interesting half: when one file is the source of truth for a generated
one, regenerate on edit rather than documenting that someone must. Agents forget; `case` does
not.

Note the shape: `|| true` at the end, and output discarded. **A hook must never fail the tool
call it is attached to** — a formatter that exits non-zero on an unrelated pre-existing offence
should not block an edit.

## On entering a worktree: bootstrap what git does not carry

Parallel agents work in separate worktrees, and a fresh worktree is missing exactly the files
that are gitignored — credentials, keys, generated bundles, downloaded type definitions. The
agent then hits a confusing failure that has nothing to do with its task.

```bash
primary_root="$(git rev-parse --path-format=absolute --git-common-dir | xargs dirname)"
# for each worktree that is not the primary one:
#   copy the gitignored files it needs from the primary root
#   run the generators whose output is gitignored
# end with: || true
```

This is the highest-value hook in a multi-worktree setup, because its absence produces failures
that look like real bugs. If a note anywhere in the project says "remember to copy X into a new
worktree", that note is a hook that has not been written yet.

## When not to use a hook

- When the command is slow. It runs on every matching tool call.
- When it can fail meaningfully. A hook's failure is invisible noise; a check that should block
  work belongs in the verification loop or in CI.
- When it changes behaviour rather than housekeeping. Silent, surprising edits are worse than
  an instruction that is followed most of the time.
