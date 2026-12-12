# CLAUDE.md

A Claude Code marketplace (`.claude-plugin/marketplace.json`, name `tyler-macinnis`) holding one plugin at the repo root (`.claude-plugin/plugin.json`, name `tmac-skills`, shown as "TMac skills" through `displayName`). Skills live in `skills/<name>/SKILL.md` and run as `/tmac-skills:<name>`.

## Rules

- Bump `version` in `.claude-plugin/plugin.json` (semver) in the same commit as any change to a skill or manifest. Installed copies only update when it changes. Keep `version` out of `marketplace.json`, so there is one place to bump.
- List every skill in `README.md` with its arguments and one line on what it does.
- Run `claude plugin validate .` before committing. Two warnings are expected: no icon, and this CLAUDE.md not loading for people who install the plugin (it is only for working on this repo).
- Quote `argument-hint` values in frontmatter: a bare `[a] [b]` is invalid YAML and breaks GitHub's rendering.
- The repo is public: no local paths, emails, tokens or anything else private.
- No Claude attribution in commits or PRs.
