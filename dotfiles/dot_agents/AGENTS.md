# Global instructions

## Working with me

- **Never guess. Ask.** If a requirement, value, name, path, or intent is ambiguous or unknown, ask me
  before acting. Don't fill gaps with plausible-looking assumptions (secret store names, hostnames,
  client IDs, realms, env var names, which deployments need something). If you must proceed on an
  assumption, say so explicitly and flag it in the summary.
- Stay in scope. Do what was asked; propose related changes instead of making them.
- When I give a direct instruction (e.g. "don't clone", "use X"), follow it for the rest of the session.
- NEVER read local-only env files (e.g. `.env.local`, `.envrc.local`) or config files outside the
  project directory (e.g. `~/.config/*`, `~/.claude.json`). Committed project files like `.env` are fine.

## Version control: Jujutsu (jj)

- I use **jj**, not git. Repos are jj without a colocated `.git`, so git-only tooling will not work.
- Use `jj` commands: `jj st`, `jj diff`, `jj log`, `jj describe`, `jj new`, `jj split`, `jj restore`.
- Never `git commit`, never `jj commit`/create new changes, and never push or move bookmarks unless I ask.
- Write change descriptions with the `/jj-describe` format; open MRs with `/create-mr` (one change)
  or `/create-stacked-mr` (several changes).

## Environment

- My interactive shell is **fish**. Commands I should paste must be fish-compatible.
- Projects use a nix flake + direnv dev shell. Tools like `php`, `composer` are not on the global
  PATH. When running commands yourself, use `direnv exec . <cmd>` from the project root — direnv
  doesn't auto-load in non-interactive shells.
- When possible use JetBrains MCPs (PhpStorm/GoLand) for code navigation and editing — not their
  VCS tools (`git_status`, changelists); use `jj` for version control.

## GitLab

- Code lives on gitlab.com under `ovoko-general`. Use the **GitLab MCP** tools to read remote
  repositories, MRs and pipelines. Don't clone repositories to inspect them.
- Sibling projects are checked out in `~/Projects` (e.g. `keycloak`, `saas-v2`, `orders-service`,
  `local-k8s`); reading them locally for reference is fine.
