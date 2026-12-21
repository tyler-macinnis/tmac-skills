# Changelog

## 4.0.1 - 2026-12-21

- `cleanup` says that Tier 1 ignores the days to keep, and how many of its sessions are recent, before you choose.
- `update` offers to remove old version folders when you carry on in the same session after an update. It takes that to mean you ran `/reload-plugins`.
- `cleanup` says what archiving can lose, and names the right sessions when a delete archives others.
- `update` says how to get old version folders removed when it has no record of an earlier update, and mentions them in the desktop app too.
- `commands full` describes the skills it adds itself in the same way as the rest.

## 4.0.0 - 2026-12-20

- Removed the `ask-local` skill.

## 3.1.0 - 2026-12-19

- New `ask-local` skill: Claude hands jobs that need a lot of reading for a short answer, such as summarizing a large log, to a local LLM on any OpenAI-compatible server (llama.cpp, Ollama, LM Studio, vLLM). The files go straight from disk to the model, and only its answer reaches Claude, which saves Claude's tokens. Claude finds the server and model itself when there is only one, and asks otherwise. Needs Python 3.

## 3.0.0 - 2026-12-18

- Removed the `dictionary` skill. Your `~/dictionary.md` stays where it is; delete it, and any `@~/dictionary.md` line in `~/.claude/CLAUDE.md`, if you no longer want them.

## 2.4.0 - 2026-12-17

- New `dictionary` skill: keeps `~/dictionary.md`, a dictionary that goes both ways. My words holds what you mean by your own shorthand, which Claude reads in every session once you add `@~/dictionary.md` to `~/.claude/CLAUDE.md`. Words to know holds the precise names for things you described in a roundabout way, so you can use them. Claude adds to it on its own at the end of a task and when you ask what something is called. You can also run it with a word or a description.

## 2.3.0 - 2026-12-14

- The `update` widget has a Select all button. Once everything is ticked it turns into Clear all.

## 2.2.0 - 2026-12-13

- New `cleanup` skill: finds old Claude desktop app sessions with no value left (side chats, repeat chores, junk titles, scratch one-offs, then old finished work) and deletes or archives the tier you pick.

## 2.1.1 - 2026-12-13

- `update` gives the reload advice once. If you keep going or say you reloaded, it takes your word for it instead of telling you to restart again.
- Old version folders can be removed after `/reload-plugins`, not only in a new session.

## 2.1.0 - 2026-12-13

- `commands` now lists the commands built into Claude Code, such as `/doctor`, `/clear` and `/model`, read from the Claude Code docs. Without internet it lists the rest and says so.

## 2.0.0 - 2026-12-13

- `plugin-updates` is now `update`: run `/tmac-skills:update`.
- In the Claude desktop app its report is a list with checkboxes and a button that fills in your reply.
- After updating it says how to load the new versions without a restart: `/reload-plugins`, or a new session.
- It offers to remove a plugin's old version folders only once you run it in a new session, when nothing is using them.

## 1.2.0 - 2026-12-12

- `commands` gathers its report with one bundled script, so it runs faster.
- `commands` shows descriptions only when you pass `full`.

## 1.1.0 - 2026-12-12

- Both skills are user-only: Claude no longer starts either on its own.
- `plugin-updates` runs its check from one bundled script that only fetches.

## 1.0.0 - 2026-12-12

- First release, with `commands` and `plugin-updates`.
