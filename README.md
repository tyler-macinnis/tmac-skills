# TMac skills

My Claude Code skills, as an installable plugin.

## Install

```text
/plugin marketplace add tyler-macinnis/tmac-skills
/plugin install tmac-skills@tyler-macinnis
```

Restart Claude Code, or run `/reload-plugins`, to load them. To update later, run `/tmac-skills:plugin-updates tmac-skills`.

## Skills

You type both yourself: Claude doesn't start either on its own.

- `/tmac-skills:commands [full] [filter]` reports every slash command and skill you can run in the session, grouped by where it comes from. In the Claude desktop app it shows collapsible groups with a search box; elsewhere it prints Markdown. Pass `full` to add what each one does. A small bundled shell script gathers the list in one run, so it needs bash (Git for Windows provides it). Read only.
- `/tmac-skills:plugin-updates [plugin name]` checks your installed plugins and skills for updates, explains what changed, and updates only the ones you pick. The check runs a small bundled shell script that only fetches, so it needs git and bash (Git for Windows provides both).

The tools I use are listed in [uses](https://github.com/tyler-macinnis/uses).
