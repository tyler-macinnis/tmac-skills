# CLAUDE.md

A Claude Code marketplace (`.claude-plugin/marketplace.json`, name `tyler-macinnis`) holding one plugin at the repo root (`.claude-plugin/plugin.json`, name `tmac-skills`, shown as "TMac skills" through `displayName`). Skills live in `skills/<name>/SKILL.md` and run as `/tmac-skills:<name>`.

## Rules

- Bump `version` in `.claude-plugin/plugin.json` (semver) in the same commit as any change to a skill or manifest. Installed copies only update when it changes. Keep `version` out of `marketplace.json`, so there is one place to bump.
- Add an entry at the top of `CHANGELOG.md` with every version bump, saying what a user would notice. `update` shows people its first 40 lines.
- List every skill in `README.md`: a row in the table with its arguments and one line on what it does, and a short section with example commands and what it changes. Keep the README to what someone using the plugin needs to know: no sample output and no notes on how a skill works inside.
- When a change alters what someone using the plugin sees or needs (a skill added, removed or renamed, its arguments, output, behavior or requirements, or the install steps), update `README.md` in the same commit. Leave it alone for internal changes.
- Run `claude plugin validate .` before committing. Two warnings are expected: no icon, and this CLAUDE.md not loading for people who install the plugin (it is only for working on this repo).
- Quote `argument-hint` values in frontmatter: a bare `[a] [b]` is invalid YAML and breaks GitHub's rendering.
- The repo is public: no local paths, emails, tokens or anything else private.
- No Claude attribution in commits or PRs.
