---
name: create-mr
description: Creates a single GitLab merge request via the GitLab MCP from the one jj change between trunk and @, using the commit subject as title and the commit body, minus trailers like Co-Authored-By, as description, and assigning the MR author. Use when the user asks to create/open a merge request or MR for one change, or invokes /create-mr. For several changes, use create-stacked-mr.
model: haiku
---

# Create merge request

Open a GitLab MR for the single jj change between trunk and `@`, targeting the
trunk branch. Title and description come straight from the commit message; the
author (authenticated GitLab user) is assigned.

## Steps

1. List the changes:

   ```sh
   jj log -r 'trunk()..@' --reversed --no-graph \
     -T 'change_id.short() ++ " " ++ commit_id.short() ++ " " ++ bookmarks ++ "\n" ++ description ++ "\n---\n"'
   ```

   - Drop `@` if it is empty with no description.
   - If more than one change remains, stop and tell the user to use
     `/create-stacked-mr` instead. Create nothing.
   - If the change has no bookmark or no description, stop and ask the user.

2. Verify the bookmark is pushed and up to date:

   ```sh
   jj bookmark list --all <bookmark>
   ```

   The `@origin` entry must exist and point to the same commit as the local
   bookmark. If not, stop and tell the user. Never push automatically.

3. Resolve the project and trunk branch:
   - `jj git remote list` → take the `origin` URL and strip host and `.git`
     to get the project path (e.g.
     `git@gitlab.com:group/sub/project.git` → `group/sub/project`).
   - Trunk branch = the trunk bookmark (`jj log -r 'trunk()'`), usually
     `main`.

4. Get the author: `mcp__GitLab__get_user` with `me: true` → `username`.

5. Check for an existing MR: `mcp__GitLab__list_merge_requests` filtered by
   the source branch, state `opened`. If one exists, skip creation and keep
   its URL for the report.

6. Create the MR with `mcp__GitLab__save_merge_request`:
   - `project_id`: project path
   - `source_branch`: the change's bookmark
   - `target_branch`: trunk branch
   - `title`: commit subject line
   - `description`: commit body (everything after the subject and the blank
     line), verbatim, except without trailer lines like `Co-Authored-By:`
     (and the blank line before them); add no attribution footer either
   - `assignees`: `[<username>]`

7. Report the MR: URL, source → target branch, assignee, and whether it was
   created or already existed.
