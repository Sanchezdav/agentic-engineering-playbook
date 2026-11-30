# Editor conventions template

For any project where a **visual editor** owns part of the product and the **repository**
owns the code: a game engine editor, a CMS, a design tool, a notebook environment, a
low-code builder.

The problem this solves: code needs to find objects a human placed by hand in another tool.
The naive solution is a hard-coded path, which breaks the moment anyone reorganizes
anything — and an agent will hard-code the first path it sees unless the convention is
written down.

```markdown
# <Editor> Conventions

## Ownership
- **The repository owns** <code, schemas, configuration>. Never edit these inside <editor>.
- **<Editor> owns** <scenes, layouts, assets, lighting, copy>. Never recreate these in code.
- After any change in <editor>, a human must <publish / sync / re-index>.

## How code finds editor-owned objects
Objects are located by **<the lookup mechanism: tags, labels, stable ids, a manifest>**,
never by path or hierarchy position.

| <Tag/label> | Applied to | Attributes | Meaning |
| --- | --- | --- | --- |
| `<Name>` | <the object type it goes on> | `<Attr>: <type>` | <what code does with it> |

## Rules
- A <tag> goes on <the root of the object>, not on its children.
- Every <tag> requires <its attributes>; an object missing them is a validation failure, not
  a default.
- <Which objects must be excluded from <an optimization or batching mechanism>, and why.>
- <Naming scheme for anything code enumerates, e.g. `Chunk_<x>_<z>`.>

## Validation
<The script that checks all of the above, how to run it, and what it reports.> Run it before
<publishing>. <An editor-owned mistake is invisible in code review, so this script is the
only review it gets.>
```

## Why this shape

**A validator is not optional here.** Editor-owned content never appears in a diff, so it
gets no code review. A script that walks the scene and checks the conventions is the only
review that mistake will ever receive — and it is the single highest-value thing to build in
this category.

**"Missing attributes is a failure, not a default."** Defaults hide authoring mistakes until
something behaves subtly wrong in production. Fail loudly at load time instead.

**Say which objects must be excluded from automatic optimizations.** Batching, level-of-detail
and static-baking mechanisms generally assume nothing moves. Anything code moves at runtime
has to opt out, and this failure is visually confusing rather than obviously broken — see
[`docs/measurements/render-budget.md`](../docs/measurements/render-budget.md) for a case
where that distinction mattered.
