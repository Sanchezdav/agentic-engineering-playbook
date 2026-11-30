# Skill template

A skill is a procedure an agent loads **instead of** improvising one: a repeatable task
written down once, so every run does it the same way. It is the unit you reach for when you
notice yourself giving the same instructions a third time.

The frontmatter is not decoration — it is the retrieval mechanism. An agent decides whether
to load a skill from the `description` alone, so that line is doing more work than anything
in the body.

```markdown
---
name: <kebab-case-name>
description: <What it does, then WHEN to use it. Write the trigger in the words a user
  would actually type, including the phrases they use for it. This sentence is the only
  thing an agent sees when deciding whether to load the skill.>
disable-model-invocation: <true if only a human should trigger it; omit otherwise>
---

<One or two sentences: what this produces, and what the agent should have in hand before
starting. If there is a single artifact it writes, name its path here.>

## When this does not apply
<The near-miss cases that should NOT load this skill, and what to do instead. Skipping this
section is why skills fire on the wrong task.>

## Procedure

1. **<Read before acting.>** <Which files, specs or tickets to load first, and what to
   extract from each. Name exact paths.>
2. **<The step that is easy to get wrong.>** <Say how to do it, not just what to do.>
3. **<Produce the artifact.>** <Where it goes, what template or shape it follows.>
4. **<Verify.>** <The command to run, and what output counts as success.>
5. **<Report.>** <What to tell the human, and specifically what to flag as needing them.>

## Hard rules

- **Never <the failure mode this skill exists to prevent>.** <Why — one clause.>
- **Never invent <the thing the agent will be tempted to fabricate>.** If it is missing, say
  so and stop; do not estimate, infer or fill it in.
- **<The boundary.>** <What this skill must not touch, change or publish.>
- **<What must come from the human>**, and what to leave as an explicit placeholder when it
  has not been provided.

## Shape of the output
<The structure, length and register of what this produces. Be concrete: a word count, a
section list, an example of the first line.>
```

## What makes a skill work

**Write the `description` as a trigger, not a summary.** "Drafts release notes" will not
fire. "Use when the user asks for release notes, a changelog, or what changed since the last
tag" will. Include the users' own phrasing, including the sloppy version.

**Add a "when this does not apply" section.** Most skill misfires are near misses, and the
cheapest fix is naming the neighbours explicitly.

**Say what must not be invented.** Any skill that produces prose or numbers will, under
pressure, fabricate the part it could not find. Name that part and require the agent to stop
and ask instead. This single rule is the difference between a skill you can trust unattended
and one you have to re-check every time.

**End with verification.** A skill whose last step is "produce the file" has no way to know
it worked. A skill whose last step is a command with a defined success output does.

**Keep it short, and push detail into separate files.** The skill body is loaded whenever the
skill fires; reference material can sit beside it and be read only when needed.

**One skill, one procedure.** Two procedures in one file means the agent follows the first
and skims the second.
