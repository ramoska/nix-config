---
name: nix-setup
description: >
  Scaffolds this user's standard nix flake + direnv dev environment for a project:
  flake.nix devShell, flake.lock, .envrc/.envrc.local split (nix shell opt-in,
  never forced on everyone), .env/.env.local, and matching .gitignore entries.
  Use when the user asks to add a nix env, nix flake, dev shell, or direnv setup
  to a project, or invokes /nix-setup.
---

Sets up a reproducible dev shell without forcing nix/direnv on every contributor.

## Files to create

Put `flake.nix` and `flake.lock` in a **`nix/` subdirectory**, not the repo
root — keeps the flake out of the root listing alongside app source.
Generate/check commands then run from inside `nix/` (or pass the path
explicitly, e.g. `nix flake check ./nix`). Anyone opting into the shell via
`.envrc.local` activates it with `use flake ./nix`, not bare `use flake`.

1. **`nix/flake.nix`** — a `devShells.default` via `flake-utils.lib.eachDefaultSystem`,
   inputs `nixpkgs` + `flake-utils`. Pin `nixpkgs` to the **latest stable NixOS
   release branch** (`github:NixOS/nixpkgs/nixos-YY.MM`), not `nixos-unstable`
   — stable channels get much more cache-hit coverage on the binary cache, so
   dev shells build from cache instead of rebuilding from source. Find the
   current stable branch before pinning:
   `nix flake metadata github:NixOS/nixpkgs/nixos-<candidate>` (try the latest
   plausible `YY.05`/`YY.11` pair; the one that resolv:q:es without error is
   current). Put project language toolchains (e.g. `pkgs.php85` +
   `pkgs.php85Packages.composer`) and any secondary toolchain (e.g. a
   `python3.withPackages` env for docs tooling) in `packages`. Use the
   **current** major version of a language's nixpkgs attribute, not an old
   pinned one, unless the project's own version constraint says otherwise —
   check with: `nix eval nixpkgs#<attr>.version`. Add a `shellHook` on the
   `mkShell` that prints each toolchain's version on shell entry (e.g.
   `php --version` and `composer --version`), so it's obvious at a glance
   which versions are active.
2. **`nix/flake.lock`** — generate it, don't hand-write it: `cd nix && nix flake lock`.
3. **`.envrc`** (tracked, committed) — MUST NOT contain `use flake` or any nix
   activation. Only:
   ```
   dotenv_if_exists .env
   dotenv_if_exists .env.local

   source_env_if_exists .envrc.local
   ```
   Reason: not everyone has nix installed or wants a shell auto-activated on
   `cd`. The nix shell is opt-in per-developer via `.envrc.local`.
4. **`.env`** (tracked, committed) — empty or checked-in defaults only, no
   secrets.
5. **`.gitignore`** additions (append, don't replace existing entries):
   ```
   /.env.local
   /.envrc.local
   /.direnv/
   ```
6. **`.dockerignore`**, only if one already exists in the project — append
   (don't create the file if absent, and don't replace existing entries):
   ```
   /.direnv/
   /.envrc*
   /.env.*
   /nix/
   ```

## Verification

- `nix flake check` (from inside `nix/`, or `nix flake check ./nix`) after
  writing/editing `flake.nix` — must report "all checks passed!" before
  considering the task done.
- Don't run `nix develop` interactively (it's a shell, not scriptable here);
  `nix flake check` evaluating the devShell derivation is sufficient proof it
  builds.

## What NOT to do

- Don't add `use flake` to the committed `.envrc` — that belongs in each
  developer's own `.envrc.local` if they want it.
- Don't skip `.direnv/` in `.gitignore` — direnv creates it on first `cd` and
  it must never be tracked.
- Don't hand-author `flake.lock` — always generate via `nix flake lock`.
