---
name: jj-describe
description: >
  Writes/updates a jj (Jujutsu) commit description in this user's required format:
  type-prefixed subject line, blank line, then a prose body focused on implications
  and reasoning rather than code paths. Use when the user asks to describe, redo,
  or fix a jj commit message, or invokes /jj-describe.
---

Write the description via `jj describe -m "..."`, never `git commit`.

## Format

1. First line: `type: Short description`, imperative mood, max ~72 chars.
   - `type` is one of `feat`, `fix`, `chore` (match whichever fits the change).
   - Example: `feat: Add feat#1`, `fix: Fix bug causing issue#1`.
2. Exactly one blank line after the subject.
3. Body: markdown, with level-2 (`##`) headings, in this order. Omit a section
   only if genuinely empty (e.g. no user-facing Impact).
   - `## What` — dense TL;DR of the change at a conceptual level: what now
     exists or behaves differently, in 1–3 sentences. State outcomes only — no
     mechanics, formats, config details or implementation choices; those belong
     in `## How`. No file names or line-by-line code.
     - Bad: "New service serving photos via `/{w}:{h}/{mode}/{bucket}/{path}`,
       resized by imgproxy from S3, with own autoscaling."
     - Good: "New userimages.ovoko.com service serving user-uploaded photos in
       multiple sizes."
   - `## Why` — the problem, constraint, or request behind it. Use only the
     reason the user stated or the conversation established. Never invent a
     motivation or example; if the reason is unknown, ask before writing.
   - `## How` — the approach taken, at a design/decision level (gating
     conditions, tradeoffs chosen), not a code-path narration. A few
     sentences at most.
   - `## Impact` — what this unblocks or changes for users/consumers, migration
     notes, what would be blast-radius of a bug in these changes.
   - Keep it terse: each section a sentence or two, the whole body short
     enough to read at a glance. Cut anything that restates another section.
   - Do NOT narrate the diff ("added X function", "modified Y file") in any
     section — describe effect and reasoning, not code path.
   - Do NOT mention tests in any section unless the whole change revolves
     around tests.

## Workflow

1. Inspect the change: `jj diff` (and `jj log -n 5` for context/parent commit).
2. Draft the message following the format above.
3. Apply it: `jj describe -m "..."` (or `jj describe -r <rev> -m "..."` for a
   non-working-copy revision).
4. Never `jj commit` / create a new commit unless the user explicitly asks —
   `jj describe` only edits the message of the existing working-copy commit.
