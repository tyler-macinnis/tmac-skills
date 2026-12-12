---
description: Report every slash command and skill available in this session, grouped by where it comes from
argument-hint: "[full] [filter]"
---

Give me a report of every slash command and skill I can use in this session. Read only: change nothing, install nothing, commit nothing.

Arguments: "$ARGUMENTS". If the first word is `full`, show full tables (see Report); drop it from the rest. Whatever is left is a filter: list only entries whose name or description contains it, ignoring case. Nothing left means list everything.

## Sources

- The skills and commands listed in your own context for this session. Start there, but it is not complete: skills with `disable-model-invocation: true` and commands without frontmatter are hidden from you, yet I can still type them.
- So also read these files, both to add what your list lacks and to place each entry in a group and fill in descriptions the listing cuts short:
  - `.claude/commands/*.md` and `.claude/skills/*/SKILL.md` in this project
  - `~/.claude/commands/*.md` and `~/.claude/skills/*/SKILL.md` for my user-level ones
  - `~/.claude/skills/synced/**/SKILL.md` for skills synced from my Claude account (they show as `anthropic-skills:*`)
  - for each plugin enabled in `enabledPlugins` in `~/.claude/settings.json`: its `installPath` from `~/.claude/plugins/installed_plugins.json`, then `commands/*.md` and `skills/*/SKILL.md` there. If its `.claude-plugin/plugin.json` sets `skills` or `commands` (one path or a list; a path can be a skill folder or a folder of them), use only those paths. Ignore copies for other tools (`.cursor/`, `.openclaw/`, `.github/` and the like).
- Mark entries that are hidden from you with "(you only)" after the description, so I know you won't start them on your own. If a command file has no `description`, take its first plain line.
- Skip built-in app commands such as `/clear` or `/model`. They aren't in your context; say once at the end that typing `/` shows them.

## Groups

In this order: **This project**, **User**, **From your Claude account**, then one group per plugin named after the plugin (`superpowers`, `ponytail` and so on), alphabetical, then **Built into Claude Code** for bundled skills that come from no file. Leave out empty groups. If an entry's source is unclear, put it under **Other** rather than guessing.

Within a group, sort alphabetically, ignoring case. Write each command the way I type it (`/scout`, `/superpowers:brainstorming`), take Arguments from `argument-hint` (blank if none), and keep What it does to one plain line.

## Report

The chat doesn't render HTML toggles, so:

- **If you have the inline widget tool** (`show_widget`, after its `read_me`): render the report as one widget. A summary line with the total and the count per group, a search box that filters rows as I type, then one collapsible section per group (closed by default, the group name and count on its header) holding a table of Command, Arguments and What it does. Follow the widget's own styling rules. Under it in chat, write only the summary line and the note about `/`.
- **Otherwise**, in Markdown: the summary line, then one `##` heading per group. Without `full`, each group is a single line of comma-separated command names, with "(you only)" after hidden ones. With `full`, each group is a table of Command, Arguments and What it does.
