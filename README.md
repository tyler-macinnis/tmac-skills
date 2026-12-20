# TMac skills

My Claude Code skills, as an installable plugin.

| Skill | Arguments | What it does |
| --- | --- | --- |
| [`/tmac-skills:ask-local`](#ask-local) | `[task] [server URL] [model]` | Hands big-input, short-answer jobs to a local LLM so the files never enter Claude's context |
| [`/tmac-skills:cleanup`](#cleanup) | `[days to keep]` | Finds old Claude desktop app sessions with no value left and deletes the ones you pick |
| [`/tmac-skills:commands`](#commands) | `[full] [filter]` | Lists every slash command and skill you can run in the session |
| [`/tmac-skills:update`](#update) | `[plugin name]` | Checks installed plugins and skills for updates, updates the ones you pick and clears out old versions |

## Install

```text
/plugin marketplace add tyler-macinnis/tmac-skills
/plugin install tmac-skills@tyler-macinnis
```

Then run `/reload-plugins`, or start a new session. `commands` and `update` need git and bash, and `commands` needs internet for the built-in commands. On Windows, Git for Windows provides both. `cleanup` only works in the Claude desktop app's Code tab. `ask-local` needs Python 3 and a local LLM server.

## ask-local

```text
/tmac-skills:ask-local summarize build.log
/tmac-skills:ask-local find the error in app.log using http://127.0.0.1:11434/v1 with llama3.2
```

Sends files from disk to a local LLM on any OpenAI-compatible server (llama.cpp, Ollama, LM Studio, vLLM and others), and only the model's short answer comes back to Claude. Claude also uses it on its own when a job needs a lot of reading for a short answer. It uses the server and model you name. Otherwise it looks for a server on the usual local ports and picks the server and model when there is only one, or asks you to choose. Claude treats the answer as a lead and checks key claims against the files. It changes nothing.

The files stay on your machine as long as the server runs on it or on a trusted host on your network. If the server needs an API key, set `LOCAL_AI_API_KEY`. Set `LOCAL_AI_CONTEXT` if your server doesn't report the model's context size.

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
