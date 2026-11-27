---
name: fragment
description: Capture a raw same-day fragment (a decision, a surprise, a measured number) into the content fragments log, for a future post. Use when the user says /fragment, or asks to jot down, capture or log something they just learned, decided or measured for later writing.
disable-model-invocation: true
---

Append one entry to `/Users/sanchezdav/Documents/obsidian/obsidian-personal-vault/Roblox/MasterBug/content/_FRAGMENTS.md`.

This must be **fast and dumb**. No research, no file reading, no follow-up questions, no
rewriting what the user said into better prose. One append, one line of confirmation, done.
The value of this log is that capturing costs nothing; the moment it costs something it stops
happening, and the fragments are the only part of a post that cannot be reconstructed later.

## How

1. Take the user's words as the content. Keep their phrasing.
2. Classify into the fields that actually apply — omit the rest. Never pad with empty fields:
   - `decided:` a decision, and what it rules out
   - `surprised:` the thing they did not expect
   - `number:` a measured figure, **with where it came from**
   - `issue:` a GitHub issue number, if they named one or it is obvious from the session
3. Append under a `## YYYY-MM-DD — short label` heading, using today's date. If today's heading
   already exists, add the bullets under it rather than making a second one.
4. Confirm in one short line. Do not print the file back.

## Rules

- **Never invent a number.** If the user says "it got way faster", write that, not a percentage.
- **Never upgrade a hunch into a claim.** "I think shadows are the problem" stays a hunch.
- If the user is mid-task, do not derail: append and return to what you were doing.
- If something is worth a whole post, note it in `Notes` on the entry — do **not** start drafting.
