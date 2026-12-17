---
name: create-stacked-mr
description: Creates stacked GitLab merge requests via the GitLab MCP from several jj changes — one MR per change, each targeting the previous change's branch — using the commit subject as title and the commit body, minus trailers like Co-Authored-By, as description, and assigning the MR author. Use when the user asks to create/open stacked merge requests or MRs for several changes, or invokes /create-stacked-mr. For a single change, use create-mr.
model: sonnet
---

# Create stacked merge requests

Open GitLab MRs for the jj changes between trunk and `@`. Each change gets its
own MR; with several changes the MRs are stacked, each targeting the previous
change's branch. Title and description come straight from the commit message;
the author (authenticated GitLab user) is assigned.

## Steps

1. List the changes, oldest first:

   ```sh
   jj log -r 'trunk()..@' --reversed --no-graph \
     -T 'change_id.short() ++ " " ++ commit_id.short() ++ " " ++ bookmarks ++ "\n" ++ description ++ "\n---\n"'
   ```

   - Drop `@` if it is empty with no description.
   - If any remaining change has no bookmark or no description, stop and ask
     the user.

2. Verify every bookmark is pushed and up to date:

   ```sh
   jj bookmark list --all <bookmark>...
   ```

   Each `@origin` entry must exist and point to the same commit as the local
   bookmark. If not, stop and tell the user. Never push automatically.

3. Resolve the project and trunk branch:
   - `jj git remote list` → take the `origin` URL and strip host and `.git`
     to get the project path (e.g.
     `git@gitlab.com:group/sub/project.git` → `group/sub/project`).
   - Trunk branch = the trunk bookmark (`jj log -r 'trunk()'`), usually
     `main`.

4. Get the author: `mcp__GitLab__get_user` with `me: true` → `username`.

5. Check for existing MRs: `mcp__GitLab__list_merge_requests` filtered by
   each source branch, state `opened`. Skip changes that already have one
   (keep its URL for the report).

6. Create MRs in order, oldest first, with
   `mcp__GitLab__save_merge_request`:
   - `project_id`: project path
   - `source_branch`: the change's bookmark
   - `target_branch`: the previous change's bookmark; trunk branch for the
     first change
   - `title`: commit subject line
   - `description`: commit body (everything after the subject and the blank
     line), verbatim, except without trailer lines like `Co-Authored-By:`
     (and the blank line before them); add no attribution footer either
   - `assignees`: `[<username>]`

7. Report each MR in stack order: URL, source → target branch, assignee, and
   whether it was created or already existed.
