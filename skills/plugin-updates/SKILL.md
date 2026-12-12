---
description: Check installed Claude Code plugins and skills for updates, explain what changed, and offer to update them
argument-hint: "[plugin name]"
---

Check my installed Claude Code plugins and skills for updates, tell me what changed, and offer to update them. Nothing changes until I say which ones to update.

Scope: "$ARGUMENTS". If empty, check everything installed. Otherwise check only plugins whose name contains it.

On Windows Git Bash, set `MSYS_NO_PATHCONV=1` before any `git show <ref>:<path>`, or the path gets mangled.

## 1. Inventory

- Plugins: read `~/.claude/plugins/installed_plugins.json`. For each `name@marketplace` entry take `version`, `gitCommitSha`, `installPath`, `scope` and `entryDeclarations.relativeSource` (the plugin's folder inside its marketplace repo, `./` if missing).
- Marketplaces: read `~/.claude/plugins/known_marketplaces.json` for each one's `installLocation` and source repo.
- Standalone skills: every folder in `~/.claude/skills/` that is its own git clone (has a `.git`). Skip `~/.claude/skills/synced/`: the Claude app syncs those itself.

## 2. Check, without changing anything

Only fetch. Never pull, reset or check out in this step.

For each marketplace folder, run `git fetch --quiet origin` and resolve the remote head as `origin/HEAD`, falling back to `origin/main`. If a fetch fails, note it and move on.

For each plugin:

- **Remote version:** the first `version` found in `<relativeSource>/.claude-plugin/plugin.json`, then `<relativeSource>/plugin.json`, then this plugin's entry in `.claude-plugin/marketplace.json`, all read at the remote head with `git show`.
- **New commits:** `git log --no-merges --format='%cs %s' <gitCommitSha>..<remote head> -- <relativeSource>`. Limiting it to the plugin's folder matters in monorepo marketplaces. If `gitCommitSha` is missing from the clone, compare against the clone's `HEAD`.
- **Status:**
  - `update`: the remote version is higher than the installed one.
  - `new commits, same version`: commits exist but the version didn't change. `claude plugin update` may say it's already up to date, and only a reinstall picks them up.
  - `up to date`: no new commits.
  - A plugin with no version anywhere is installed by commit (its installed `version` is a short SHA). Judge it by new commits alone, and show `<short sha> (+N commits)` as available.

For each standalone skill clone: `git fetch`, then count and list `HEAD..@{u}`.

Also look for leftovers, report only:

- marketplaces that no installed plugin comes from
- folders in `~/.claude/plugins/cache/<marketplace>/` that don't match an installed plugin's `installPath`. An older version folder next to the current one is only a leftover after Claude Code has restarted since the update, because a running session may still load from it.

## 3. Read what changed

For every plugin with an update or new commits, read its commit subjects, and for a version bump the release notes or `CHANGELOG.md` at the remote head if there is one. Summarize in plain words what a user would notice: new skills or commands, behavior changes, fixes. Skip CI, tests, translations and chores unless they're all there is. Call out anything breaking, removed or renamed, and any new hook, since hooks run on every session.

## 4. Report

One table, updates first, then new commits with the same version, then up to date:

```markdown
| Plugin | Installed | Available | What changed |
|---|---|---|---|
| superpowers | 7.0.2 | **7.1.0** | Fewer brainstorming questions, faster small fixes |
| mattpocock-skills | 1.3.2 | 1.3.2 (+46 commits) | tdd and grilling skill changes; needs a reinstall |
| humanizer | 4.0.0 | up to date | |
```

Then list standalone skill updates, leftovers and failed fetches, each in a line. If everything is up to date and there are no leftovers, say so in one line and stop.

## 5. Offer to update

Ask me with the question tool which to update (multi-select, one option per plugin with something new, plus "None"). Then, for each one I pick:

- `update`: `claude plugin marketplace update <marketplace>`, then `claude plugin update <name>@<marketplace> --scope <scope>`.
- `new commits, same version`: `claude plugin marketplace update <marketplace>`, then `claude plugin update`. If it reports no update, run `claude plugin uninstall <name>@<marketplace> --scope <scope> --keep-data` and `claude plugin install <name>@<marketplace> --scope <scope>`.
- Standalone skill: `git -C <folder> pull --ff-only`. If it doesn't fast-forward, stop and tell me why instead of forcing it.

If a command asks to confirm a marketplace-declared command, show me that command and wait for my yes. Never pass `-y` or `--accept-command` for me.

Offer leftover cleanup as a separate question, after the updates, naming each folder or marketplace. Remove marketplaces with `claude plugin marketplace remove <name>` and cache folders by deleting them.

## 6. Finish

Re-read `installed_plugins.json` to confirm the new versions. Change no files in the current project and don't commit. Then report in one line what was updated, what failed and why, and that a restart of Claude Code is needed to load the updates.
