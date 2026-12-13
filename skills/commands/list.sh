#!/usr/bin/env bash
# Usage: list.sh "<filter>" [full]   (run from the project folder; an empty filter lists everything)
# Prints every skill and command file Claude Code loads here, then the built-in commands from the
# Claude Code docs, as the report's data, one group per line:
#   ["group","/prefix:",[["name","argument-hint",you_only],...]],
# With full, each entry ends with its description. The filter matches descriptions either way.
# you_only is 1 when the model can't start it: disable-model-invocation, or a command with no frontmatter.
# Read only.
# shortcut: reads the JSON settings line by line, so it needs them pretty-printed (Claude Code writes them so); use a JSON parser if that changes.
claude=$HOME/.claude filter=$1 full=$2

# group <title> <prefix> <files...>
group() {
  local title=$1 prefix=$2
  shift 2
  [ $# -gt 0 ] || return 0
  awk -v filter="$filter" -v full="$full" '
    function val(s) { sub(/^[^:]*:[ \t]*/, "", s); gsub(/^["\047]|["\047][ \t]*$/, "", s); return s }
    function flush(   n, i, k, rest) {
      if (file == "") return
      n = split(file, p, "/")
      if (name == "") { name = p[n]; sub(/\.md$/, "", name); if (name == "SKILL") name = p[n - 1] }
      # a command in a subfolder is named by its path: commands/db/migrate.md is db:migrate.
      # "//" marks the end of the commands folder (see the find calls below).
      rest = file; while (i = index(rest, "//")) rest = substr(rest, i + 2)
      if (rest != file && file !~ /SKILL\.md$/) { name = rest; sub(/\.md$/, "", name); gsub("/", ":", name) }
      if (desc == "") desc = body
      # match the whole description, then shorten it
      if (filter != "" && !index(tolower(prefix name " " desc), tolower(filter))) return
      i = index(desc, ". "); if (i) desc = substr(desc, 1, i)
      if (length(desc) > 110) desc = substr(desc, 1, 109) "..."
      gsub(/[\\"]/, "\\\\&", hint); gsub(/[\\"]/, "\\\\&", desc)
      k = tolower(name); if (k in seen) return; seen[k] = 1
      rows[k] = "[\"" name "\",\"" hint "\"," (hidden ? 1 : 0) (full == "full" ? ",\"" desc "\"" : "") "]"
    }
    FNR == 1 { flush(); file = FILENAME; name = hint = desc = body = ""; fm = ($0 ~ /^---/); hidden = !fm && file !~ /SKILL\.md$/; more = 0; if (fm) next }
    fm && /^---/ { fm = 0; next }
    fm && more && /^[ \t]/ { sub(/^[ \t]+/, ""); sub(/[ \t\r]+$/, ""); desc = desc (desc == "" ? "" : " ") $0; next }
    fm { more = 0 }
    fm && /^name:/ { name = val($0) }
    fm && /^argument-hint:/ { hint = val($0) }
    fm && /^disable-model-invocation:[ \t]*true/ { hidden = 1 }
    # a description can run on over indented lines, after ">" or "|" or as plain folded text
    fm && /^description:/ { sub(/[ \t\r]+$/, ""); desc = val($0); if (desc ~ /^[>|][+-]?$/) desc = ""; more = 1 }
    !fm && body == "" && /^[^#<` \t\r-]/ { body = $0 }
    END {
      flush()
      n = asorti_(rows, keys)
      if (!n) exit
      printf "[\"%s\",\"%s\",[", title, prefix
      for (i = 1; i <= n; i++) printf "%s%s", rows[keys[i]], (i < n ? "," : "")
      print "]],"
    }
    # portable sort of the keys (asorti is gawk only)
    function asorti_(a, out,   k, n, i, j, t) {
      n = 0; for (k in a) out[++n] = k
      for (i = 2; i <= n; i++) { t = out[i]; for (j = i - 1; j >= 1 && out[j] > t; j--) out[j + 1] = out[j]; out[j + 1] = t }
      return n
    }
  ' title="$title" prefix="$prefix" "$@" | tr -d '\r'
}

# files <folder>: its commands/**/*.md and skills/*/SKILL.md that exist
files() {
  local f
  find "$1/commands//" -name '*.md' 2>/dev/null
  for f in "$1"/skills/*/SKILL.md; do [ -f "$f" ] && printf '%s\n' "$f"; done
}

# paths <plugin.json> <key>: the string or list of strings that key holds
paths() {
  tr -d '\r\n' <"$1" | sed -n 's/.*"'"$2"'"[ \t]*:[ \t]*\(\[[^]]*\]\|"[^"]*"\).*/\1/p' | grep -o '"[^"]*"' | tr -d '"'
}

mapfile -t f < <(files .claude)
group "This project" / "${f[@]}"
mapfile -t f < <(files "$claude")
group "User" / "${f[@]}"
mapfile -t f < <(find "$claude/skills/synced" -name SKILL.md 2>/dev/null)
group "From your Claude account" /anthropic-skills: "${f[@]}"

# Enabled plugins: user settings, then the project's, then local; the last one to mention a plugin wins.
enabled=$(cat "$claude/settings.json" .claude/settings.json .claude/settings.local.json 2>/dev/null |
  sed -n 's/^[ \t]*"\([^"]*@[^"]*\)"[ \t]*:[ \t]*\(true\|false\).*/\1 \2/p' |
  awk '{ on[$1] = $2 } END { for (p in on) if (on[p] == "true") print p }' | sort -f)
for id in $enabled; do
  # the first installPath after the plugin's key
  dir=$(awk -v key="\"$id\"" 'index($0, key) { hit = 1 } hit && /"installPath"/ { sub(/^[^:]*:[ \t]*"/, ""); sub(/",?[ \t\r]*$/, ""); gsub(/\\\\/, "/"); print; exit }' "$claude/plugins/installed_plugins.json" 2>/dev/null)
  [ -d "$dir" ] || continue
  f=() manifest=$dir/.claude-plugin/plugin.json
  mapfile -t c < <([ -f "$manifest" ] && paths "$manifest" commands)
  mapfile -t s < <([ -f "$manifest" ] && paths "$manifest" skills)
  [ ${#c[@]} -gt 0 ] || c=(commands)
  [ ${#s[@]} -gt 0 ] || s=(skills)
  # a commands path is one file or a folder
  for p in "${c[@]}"; do
    [ -f "$dir/$p" ] && f+=("$dir/$p")
    while IFS= read -r x; do f+=("$x"); done < <(find "$dir/${p%/}//" -type f -name '*.md' 2>/dev/null)
  done
  # a skills path is one skill folder or a folder of them
  for p in "${s[@]}"; do
    for x in "$dir/$p/SKILL.md" "$dir/$p"/*/SKILL.md; do [ -f "$x" ] && f+=("$x"); done
  done
  group "${id%@*}" "/${id%@*}:" "${f[@]}"
done

# Built-in commands ship inside Claude Code, not as files, so read the table in its docs.
# shortcut: the docs list the latest version's commands, some of which this version or account lacks; read them from the binary if Claude Code ever exposes a list.
docs=$(curl -sfL -m 10 https://code.claude.com/docs/en/commands.md 2>/dev/null) ||
  echo "built-in commands unavailable: could not read the Claude Code docs" >&2
printf '%s\n' "$docs" | awk -v filter="$filter" -v full="$full" '
  /^\| `\// {
    line = $0; gsub(/\\\|/, "\001", line)   # an escaped pipe inside a cell
    split(line, c, "|")
    cmd = c[2]; gsub(/^[ \t]*`\/|`[ \t]*$/, "", cmd)
    i = index(cmd, " "); name = i ? substr(cmd, 1, i - 1) : cmd; hint = i ? substr(cmd, i + 1) : ""
    desc = c[3]; sub(/^[ \t]*\*\*[^*]*\*\*[ \t]*/, "", desc)   # a lead-in such as **[Skill](...).**
    while (match(desc, /\[[^]]*\]\([^)]*\)/)) { t = substr(desc, RSTART + 1, RLENGTH); sub(/\]\(.*/, "", t); desc = substr(desc, 1, RSTART - 1) t substr(desc, RSTART + RLENGTH) }
    gsub(/[`*]/, "", desc); gsub(/^[ \t]+|[ \t]+$/, "", desc); gsub(/\001/, "|", desc); gsub(/\001/, "|", hint)
    if (filter != "" && !index(tolower("/" name " " desc), tolower(filter))) next
    i = index(desc, ". "); if (i) desc = substr(desc, 1, i)
    if (length(desc) > 110) desc = substr(desc, 1, 109) "..."
    gsub(/[\\"]/, "\\\\&", hint); gsub(/[\\"]/, "\\\\&", desc)
    if (name in seen) next; seen[name] = 1
    out = out (out == "" ? "" : ",") "[\"" name "\",\"" hint "\",0" (full == "full" ? ",\"" desc "\"" : "") "]"
  }
  END { if (out != "") print "[\"Built into Claude Code\",\"/\",[" out "]]," }
'
