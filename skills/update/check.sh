#!/usr/bin/env bash
# Usage: check.sh <session id> <data folder> [<marketplace name or folder> <installed commit> <plugin folder in the repo> ...]   (three per plugin)
#        check.sh updated <session id> <data folder>   (after updating: remembers which session did it)
# Fetches each clone once, then prints what its remote head has for each plugin:
# the version line, the new commits in the plugin's folder, and the top of its changelog.
# Does the same for standalone skill clones, lists the plugin cache folders,
# and ends by saying whether a new session has started since the last update.
# Fetch only: never pulls, resets or checks out.
# Every <ref>:<path> starts its path with ./ or Git Bash on Windows mangles it.
claude=$HOME/.claude seen='' failed=''
[ "$1" = updated ] && mode=updated && shift
session=$1 data=${2:-$claude/plugins/data/tmac-skills}
shift 2
if [ -n "$mode" ]; then
  mkdir -p "$data" && printf '%s\n' "$session" >"$data/updated-in"
  exit
fi
# Standalone skills: git clones in the skills folder, except synced/, which the Claude app syncs itself.
for g in "$claude"/skills/*/.git; do
  [ -e "$g" ] && [ "${g%/.git}" != "$claude/skills/synced" ] && set -- "$@" "${g%/.git}" HEAD ./
done
while [ $# -ge 3 ]; do
  repo=$1 sha=$2 rel=${3%/}
  shift 3
  [ -d "$repo" ] || repo=$claude/plugins/marketplaces/$repo
  echo "== $repo $rel"
  case $seen in *"|$repo|"*) ;; *)
    seen="$seen|$repo|"
    git -C "$repo" fetch --quiet origin || failed="$failed|$repo|" ;;
  esac
  case $failed in *"|$repo|"*) echo "fetch failed"; continue ;; esac
  head=origin/HEAD
  git -C "$repo" rev-parse --verify --quiet "$head" >/dev/null || head=origin/main
  version=$(for f in .claude-plugin/plugin.json plugin.json; do git -C "$repo" show "$head:./$rel/$f" 2>/dev/null; done | grep -m1 '"version"')
  # No version in the plugin itself: print the marketplace file, which may hold one.
  [ -n "$version" ] || version=$(git -C "$repo" show "$head:./.claude-plugin/marketplace.json" 2>/dev/null)
  echo "remote: ${version:-no version}"
  git -C "$repo" cat-file -e "$sha^{commit}" 2>/dev/null || sha=HEAD # that commit isn't in the clone
  count=$(git -C "$repo" rev-list --no-merges --count "$sha..$head" -- "$rel")
  echo "new commits: $count"
  [ "$count" -gt 0 ] || continue
  git -C "$repo" log --no-merges --format='%cs %s' -25 "$sha..$head" -- "$rel"
  for f in CHANGELOG.md RELEASE-NOTES.md; do git -C "$repo" show "$head:./$rel/$f" 2>/dev/null | head -40; done
done
echo "== cache folders"
ls -d "$claude"/plugins/cache/*/*/*/ 2>/dev/null || true
# shortcut: only knows about updates this skill made, so an update made another way in this session still reads "yes"; compare each folder's .orphaned_at with the session's start if that bites.
last=$(cat "$data/updated-in" 2>/dev/null)
if [ -n "$last" ] && [ "$last" != "$session" ]; then new=yes; else new=no; fi
echo "new session since the last update: $new"
