---
name: cleanup
description: Find old Claude desktop app sessions that no longer have value, sort them into tiers and delete the ones you pick
argument-hint: "[days to keep, default 3]"
disable-model-invocation: true
allowed-tools:
  - mcp__ccd_session_mgmt__list_sessions
---

Find my old Claude Code sessions that no longer have any value and delete the ones I pick. Nothing is deleted until I choose a tier, and the app asks me to approve each batch.

This needs the Claude desktop app's session tools (`list_sessions`, `delete_session`, `archive_session`). Without them, say the skill only works in the desktop app's Code tab and stop.

Days to keep: "$ARGUMENTS". Empty means 3. Recent means last active within that many days. It limits only Tier 2: Tier 1 ignores age.

## 1. List

Call `list_sessions` with `include_archived: true` and `limit: 500`. If the result is saved to a file because it's too big, parse that file with a short Python or PowerShell script. Don't read it whole.

## 2. Sort

Put every session in exactly one group, checking them in this order:

1. **Keep**: `live` is true, `pinned`, a `state` of `working` or `needs_input`, an open pull request, or personal (job search, resume, interview prep, travel, gifts, money, health). This session is never in the list.
2. **Tier 1, no value**, whatever its age:
   - side chats (`sideChat`)
   - repeat runs of the same skill or chore: the same or nearly the same title three or more times, such as plugin updates, command lists or memory cleanup
   - junk titles: "New session", "Side chat", or a word or two that says nothing
   - quick one-offs in a scratch folder (a `cwd` under `scratch-workspaces`): installs, settings tweaks, quick questions
3. **Tier 2, finished work**: everything else last active before the cutoff. Its work is in git or done.
4. **Keep**: whatever is left, which is recent.

Judge from the title and folder only. Don't open transcripts.

## 3. Ask

Ask me with the question tool, in one question: how many sessions there are, the count in each tier with a few example titles, how many of Tier 1 are recent, Tier 2 broken down by folder, and what is kept. Options:

- **Tier 1 only** (recommended)
- **Tier 1 + Tier 2**
- **Archive instead**: archive both tiers. A session can be reopened, but its worktree is cleaned up: uncommitted changes stay about 30 days, and files Git ignores can be deleted for good

If both tiers are empty, say so in one line and stop.

## 4. Delete

Call `delete_session` with up to 25 ids per call until all are done. Pass a short `reason` such as `Cleanup batch 2 of 5`. Never pass `force_worktree_cleanup`: a session with uncommitted work is skipped, and that's what I want.

For **Archive instead**, call `archive_session` for each one.

## 5. Report

Say how many were deleted or archived, how many are left, and list anything skipped with its reason. Name any session the app archived as a side effect (deleting a session archives its side sessions), so I can bring it back from the Archived list.
