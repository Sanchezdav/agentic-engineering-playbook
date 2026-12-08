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
#   COPY what was downloaded or handed to you (keys, large type definitions)
#   GENERATE what is derived from a tracked file (bundles, sourcemaps, route tables)
#   create the directories that only have to exist
# end with: || true
```

**Copy what was downloaded; generate what is derived.** This distinction is the whole trick. A
copied derived file is worse than a missing one: it is silently stale, and it stays wrong until
something inexplicable breaks. A re-downloaded large file is merely slow. So copy the
multi-megabyte type definitions, and regenerate the sourcemap — with the copy as a fallback for
when the generator is not on `PATH`.

**Find out what the worktree actually needs before you script it.** The obvious list is usually
wrong, and wrong in the expensive direction. On the project this came from, the script was going
to run the package manager, until a look at the manifest showed it declared no dependencies at
all and the one real dependency was vendored into the source tree. The directory only had to
*exist*. That removed a slow step, and with it a dependency on an x86 translation layer that the
package manager needed on that machine. Read the manifest, then write the hook.

**Then break the worktree and watch the hook fix it.** Delete the files, run it, and check that
all of them come back, that the exit code is zero, and that the primary checkout was left
untouched. A hook that has never fired is indistinguishable from one that does not work, and
this one runs where nobody is looking.

This is the highest-value hook in a multi-worktree setup, because its absence produces failures
that look like real bugs. If a note anywhere in the project says "remember to copy X into a new
worktree", that note is a hook that has not been written yet — and a note only helps when
somebody happens to recall it, which is precisely the property a hook does not need.

## When not to use a hook

- When the command is slow. It runs on every matching tool call.
- When it can fail meaningfully. A hook's failure is invisible noise; a check that should block
  work belongs in the verification loop or in CI.
- When it changes behaviour rather than housekeeping. Silent, surprising edits are worse than
  an instruction that is followed most of the time.
