---
name: plugin-updates
description: Check installed Claude Code plugins and skills for updates, explain what changed, and offer to update them
argument-hint: "[plugin name]"
disable-model-invocation: true
allowed-tools:
  - Bash(bash "${CLAUDE_SKILL_DIR}/check.sh" *)
---

Check my installed Claude Code plugins and skills for updates, tell me what changed, and offer to update them. Nothing changes until I say which ones to update.

Scope: "$ARGUMENTS". Empty means everything installed. Otherwise only plugins whose name contains it, with no standalone skills or leftovers.

## 1. Check

Read `~/.claude/plugins/installed_plugins.json` and `~/.claude/plugins/known_marketplaces.json`. Then run `check.sh`, next to this file, once with the Bash tool, giving it three arguments for each `name@marketplace` plugin:

1. its marketplace name, or the marketplace's `installLocation` when that is not `~/.claude/plugins/marketplaces/<marketplace>`
2. its `gitCommitSha`, or `HEAD` if it has none
3. its folder inside the marketplace repo: `relativeSource` from `entryDeclarations`. A fresh install has none: then use the plugin's `source` path in the marketplace's `.claude-plugin/marketplace.json`, or `./`.

```bash
bash "${CLAUDE_SKILL_DIR}/check.sh" ponytail 4b36f09c2754e7663f93afe1ee8b79b684e59356 ./ gitdiagram 0a1b2c3d4e5f60718293a4b5c6d7e8f901234567 ./plugins/gitdiagram
```

The script only fetches: no pull, reset or checkout. It adds the standalone skills itself (the git clones in `~/.claude/skills/`) and ends with the list of plugin cache folders. For each plugin or skill it prints `fetch failed`, or else the remote `version` line, the number of new commits in the plugin's folder since the installed commit, those commits, and the top of the changelog. When the plugin has no `version` of its own it prints the marketplace file instead: look for the plugin's entry there.

Each plugin's status:

- `update`: the remote version is higher than the installed one.
- `new commits, same version`: `claude plugin update` may say it's already up to date, and only a reinstall picks them up.
- `up to date`: no new commits.
- A plugin with no version anywhere is installed by commit (its installed `version` is a short SHA): any new commits make it an `update`.

Also find leftovers:

- marketplaces that no installed plugin comes from
- cache folders in the script's list that are no installed plugin's `installPath`. An older version next to the current one is only a leftover once Claude Code has restarted since the update, because a running session may still load from it.

## 2. Report

If every plugin is up to date and there is nothing else to list, say so in one line and stop. Otherwise, one table: updates first, then new commits with the same version, then up to date:

```markdown
| Plugin | Installed | Available | What changed |
|---|---|---|---|
| superpowers | 7.0.2 | **7.1.0** | Fewer brainstorming questions, faster small fixes |
| mattpocock-skills | 1.3.2 | 1.3.2 (+46 commits) | tdd and grilling skill changes; needs a reinstall |
| humanizer | 4.0.0 | up to date | |
```

Under Available, a plugin installed by commit reads `<short sha> (+N commits)`. Under What changed, summarize from the commits and notes, in plain words, what a user would notice: new skills or commands, behavior changes, fixes. Skip CI, tests, translations and chores unless they're all there is. Call out anything breaking, removed or renamed, and any new hook, since hooks run on every session.

Then list standalone skill updates, leftovers and failed fetches, each in a line.

## 3. Offer to update

Ask me with the question tool which to update: multi-select, one option per plugin or standalone skill with something new, plus "None", split across questions when they don't fit in one. Then, for each one I pick:

- `update`: `claude plugin marketplace update <marketplace>`, then `claude plugin update <name>@<marketplace> --scope <scope>`.
- `new commits, same version`: the same two commands. If the second reports no update, run `claude plugin uninstall <name>@<marketplace> --scope <scope> --keep-data` and `claude plugin install <name>@<marketplace> --scope <scope>`.
- Standalone skill: `git -C <folder> pull --ff-only`. If it doesn't fast-forward, stop and tell me why instead of forcing it.

If a command asks to confirm a marketplace-declared command, show me that command and wait for my yes. Never pass `-y` or `--accept-command` for me.

Offer leftover cleanup as a separate question, after the updates, naming each folder or marketplace. Remove marketplaces with `claude plugin marketplace remove <name>` and cache folders by deleting them.

## 4. Finish

Re-read `installed_plugins.json` to confirm the new versions. Then report in one line what was updated, what failed and why, and that a restart of Claude Code is needed to load the updates.
