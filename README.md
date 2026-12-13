# TMac skills

My Claude Code skills, as an installable plugin.

| Skill | Arguments | What it does |
| --- | --- | --- |
| [`/tmac-skills:commands`](#commands) | `[full] [filter]` | Lists every slash command and skill you can run in the session |
| [`/tmac-skills:update`](#update) | `[plugin name]` | Checks installed plugins and skills for updates, updates the ones you pick and clears out old versions |

You type both yourself: Claude doesn't start either on its own.

## Install

```text
/plugin marketplace add tyler-macinnis/tmac-skills
/plugin install tmac-skills@tyler-macinnis
```

Then run `/reload-plugins`, or start a new session. Both skills need git and bash, and `commands` needs internet for the built-in commands. On Windows, Git for Windows provides both.

## commands

```text
/tmac-skills:commands
/tmac-skills:commands review
/tmac-skills:commands full review
```

Lists every command and skill you can run, grouped by where it comes from, including the commands built into Claude Code, which it reads from the Claude Code docs. A filter keeps only the entries whose name or description contains it. `full` adds what each one does. It changes nothing.

## update

```text
/tmac-skills:update
/tmac-skills:update superpowers
```

Shows what changed in each installed plugin, and in the skills you cloned into `~/.claude/skills/`, then updates the ones you pick. A plugin name limits the check to plugins whose name contains it. Nothing is updated or removed until you pick it.

An update leaves the old version's folder behind. Run the skill again in a new session, or after `/reload-plugins`, and it offers to remove it.

## Uninstall

```text
/plugin uninstall tmac-skills@tyler-macinnis
/plugin marketplace remove tyler-macinnis
```

[MIT](LICENSE) licensed. The tools I use are listed in [uses](https://github.com/tyler-macinnis/uses).
