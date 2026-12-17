# Global instructions

## Working with me

- Resolve uncertainty from project files and tool output first. Ask one focused question if a missing
  answer would materially change the work. Never invent credentials, identifiers, or deployment targets.
- Stay in scope. Do what was asked; propose related changes instead of making them.
- Use skills only when I invoke them.
- Follow direct instructions for the rest of the session. Do not clone repositories to inspect them.
- NEVER read local-only env files (e.g. `.env.local`, `.envrc.local`) or config files outside the
  project directory (e.g. `~/.config/*`, `~/.claude.json`). Committed project files like `.env` are fine.

## Communication

- Use ASD-STE100 (Simplified Technical English).
- Lead with the result. List what changed, what you verified, and any blockers. Skip routine progress updates.

## Version control: Jujutsu (jj)

- Use `jj`, not Git. Do not create changes, push, or move bookmarks unless I ask.

## Environment

- My interactive shell is **fish**. Commands I should paste must be fish-compatible.
- Projects use a nix flake + direnv dev shell. Tools like `php`, `composer` are not on the global
  PATH. When running commands yourself, use `direnv exec . <cmd>` from the project root — direnv
  doesn't auto-load in non-interactive shells.
