# TMac skills

My Claude Code skills, as an installable plugin.

| Skill | Arguments | What it does |
| --- | --- | --- |
| [`/tmac-skills:cleanup`](#cleanup) | `[days to keep]` | Finds old Claude desktop app sessions with no value left and deletes the ones you pick |
| [`/tmac-skills:commands`](#commands) | `[full] [filter]` | Lists every slash command and skill you can run in the session |
| [`/tmac-skills:dictionary`](#dictionary) | `[term or description]` | Keeps a two-way dictionary: what you mean by your own words, and the precise names for things you ask Claude for |
| [`/tmac-skills:update`](#update) | `[plugin name]` | Checks installed plugins and skills for updates, updates the ones you pick and clears out old versions |

You type each one yourself, except `dictionary`, which Claude also starts on its own.

## Install

```text
/plugin marketplace add tyler-macinnis/tmac-skills
/plugin install tmac-skills@tyler-macinnis
```

Then run `/reload-plugins`, or start a new session. `commands` and `update` need git and bash, and `commands` needs internet for the built-in commands. On Windows, Git for Windows provides both. `cleanup` only works in the Claude desktop app's Code tab.

## cleanup

```text
/tmac-skills:cleanup
/tmac-skills:cleanup 7
```

Sorts your Claude desktop app sessions into two tiers. Tier 1 is side chats, repeat runs of the same chore, junk titles and quick one-offs in scratch folders. Tier 2 is finished work older than the days you keep (3 by default). It keeps open, pinned, recent and personal sessions. You pick a tier, or archive both instead, and the app asks you to approve each batch before anything is deleted. Deleted sessions can't be recovered.

## commands

```text
/tmac-skills:commands
/tmac-skills:commands review
/tmac-skills:commands full review
```

Lists every command and skill you can run, grouped by where it comes from, including the commands built into Claude Code, which it reads from the Claude Code docs. A filter keeps only the entries whose name or description contains it. `full` adds what each one does. It changes nothing.

## dictionary

```text
/tmac-skills:dictionary
/tmac-skills:dictionary debounce
/tmac-skills:dictionary the gray boxes a page shows while it loads
```

Keeps your dictionary, `~/dictionary.md`, so you and Claude understand each other better. It has two parts:

- **My words**: your own shorthand and names for things, with what you mean by them.
- **Words to know**: the precise names for things you described in a roundabout way, each with what it means, your words for it and a request that uses it.

With no argument it takes both from the conversation so far. Give it a word to add that word, or a description to add the name for what you describe. It's one file for all your projects, and you can edit it yourself.

After it first adds one of your words, it reminds you to add this line to `~/.claude/CLAUDE.md`, so Claude reads your words at the start of every session. Don't add it sooner: while the file doesn't exist, Claude goes looking for it.

```text
@~/dictionary.md
```

Claude also adds to it on its own: at the end of a task where you used a word of your own or described something without its name, and when you ask what something is called. Outside auto mode, Claude Code asks you before it does. Add `Skill(tmac-skills:dictionary)` to `permissions.allow` in `~/.claude/settings.json` to let it go ahead without asking.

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
