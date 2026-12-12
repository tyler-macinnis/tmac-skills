# TMac skills

My Claude Code skills, as an installable plugin.

| Skill | Arguments | What it does |
| --- | --- | --- |
| [`/tmac-skills:commands`](#commands) | `[full] [filter]` | Lists every slash command and skill you can run in the session |
| [`/tmac-skills:plugin-updates`](#plugin-updates) | `[plugin name]` | Checks installed plugins and skills for updates and updates the ones you pick |

You type both yourself: Claude doesn't start either on its own.

## Install

```text
/plugin marketplace add tyler-macinnis/tmac-skills
/plugin install tmac-skills@tyler-macinnis
```

Restart Claude Code, or run `/reload-plugins`, to load them.

Both skills run a small bundled shell script, so they need git and bash. On Windows, Git for Windows provides both.

## commands

```text
/tmac-skills:commands
/tmac-skills:commands review
/tmac-skills:commands full review
```

Reports every slash command and skill available in the session, grouped by where it comes from: the project, your user folder, your Claude account, each plugin, and Claude Code itself. A filter keeps only the entries whose name or description contains it. `full` adds what each one does.

In the Claude desktop app the report is a set of collapsible groups with a search box. Elsewhere it is Markdown.

<details>
<summary>Sample report</summary>

```markdown
10 commands: humanizer 1, ponytail 7, tmac-skills 2

## humanizer

/humanizer:humanizer

## ponytail

/ponytail:ponytail, /ponytail:ponytail-audit, /ponytail:ponytail-debt, /ponytail:ponytail-gain, /ponytail:ponytail-help, /ponytail:ponytail-review, /ponytail:ponytail-task-to-pr (you only)

## tmac-skills

/tmac-skills:commands (you only), /tmac-skills:plugin-updates (you only)
```

</details>

Read only: it changes nothing.

## plugin-updates

```text
/tmac-skills:plugin-updates
/tmac-skills:plugin-updates superpowers
```

Checks your installed plugins, and the skills you cloned into `~/.claude/skills/`, for updates. A plugin name limits the check to plugins whose name contains it.

<details>
<summary>Sample report</summary>

| Plugin | Installed | Available | What changed |
| --- | --- | --- | --- |
| superpowers | 7.0.2 | **7.1.0** | Fewer brainstorming questions, faster small fixes |
| mattpocock-skills | 1.3.2 | 1.3.2 (+46 commits) | tdd and grilling skill changes; needs a reinstall |
| humanizer | 4.0.0 | up to date | |

</details>

It also lists leftover marketplaces and cache folders, and offers to remove them.

The check only fetches. Nothing is updated or removed until you pick it, and if an update asks to confirm a command a marketplace declares, you are shown the command and asked first.

## Update or uninstall

To update, run `/tmac-skills:plugin-updates tmac-skills`.

To uninstall:

```text
/plugin uninstall tmac-skills@tyler-macinnis
/plugin marketplace remove tyler-macinnis
```

## More

[MIT](LICENSE) licensed. The tools I use are listed in [uses](https://github.com/tyler-macinnis/uses).
