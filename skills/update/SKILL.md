---
name: update
description: Check installed Claude Code plugins and skills for updates, explain what changed, update the ones you pick and clear out old versions
argument-hint: "[plugin name]"
disable-model-invocation: true
allowed-tools:
  - Bash(bash "${CLAUDE_SKILL_DIR}/check.sh" *)
---

Check my installed Claude Code plugins and skills for updates, tell me what changed, and offer to update them. Nothing changes until I say which ones to update.

Scope: "$ARGUMENTS". Empty means everything installed. Otherwise only plugins whose name contains it, with no standalone skills or leftovers.

## 1. Check

Read `~/.claude/plugins/installed_plugins.json` and `~/.claude/plugins/known_marketplaces.json`. Then run `check.sh`, next to this file, once with the Bash tool. Its first two arguments are always the two quoted ones below, copied as they are. Then three arguments for each `name@marketplace` plugin:

1. its marketplace name, or the marketplace's `installLocation` when that is not `~/.claude/plugins/marketplaces/<marketplace>`
2. its `gitCommitSha`, or `HEAD` if it has none
3. its folder inside the marketplace repo: `relativeSource` from `entryDeclarations`. A fresh install has none: then use the plugin's `source` path in the marketplace's `.claude-plugin/marketplace.json`, or `./`.

```bash
bash "${CLAUDE_SKILL_DIR}/check.sh" "${CLAUDE_SESSION_ID}" "${CLAUDE_PLUGIN_DATA}" ponytail 4b36f09c2754e7663f93afe1ee8b79b684e59356 ./ gitdiagram 0a1b2c3d4e5f60718293a4b5c6d7e8f901234567 ./plugins/gitdiagram
```

The script only fetches: no pull, reset or checkout. It adds the standalone skills itself (the git clones in `~/.claude/skills/`), lists the plugin cache folders, and ends with `new session since the last update: yes` or `no`. For each plugin or skill it prints `fetch failed`, or else the remote `version` line, the number of new commits in the plugin's folder since the installed commit, those commits, and the top of the changelog. When the plugin has no `version` of its own it prints the marketplace file instead: look for the plugin's entry there.

Each plugin's status:

- `update`: the remote version is higher than the installed one.
- `new commits`: new commits with the same version. `claude plugin update` may say it's already up to date, and only a reinstall picks them up.
- `up to date`: no new commits.
- `failed`: the fetch failed.
- A plugin with no version anywhere is installed by commit (its installed `version` is a short SHA): any new commits make it an `update`.

Also find leftovers:

- marketplaces that no installed plugin comes from
- cache folders in the script's list that are no installed plugin's `installPath`, but only when the script's last line says `yes`, or I've said I reloaded or restarted since the last update, or I'm carrying on in this session after an update, which counts as having reloaded. Otherwise this session may still load from them: they are not leftovers yet.

## 2. Report

If every plugin is up to date and there is nothing else to list, say so in one line and stop.

Otherwise the report has one row per plugin, standalone skill and leftover, in this order: `update`, `new commits`, `leftover`, `failed`, `up to date`. Each row is a name, what is installed, what is available, the status and what changed:

- Available is the new version on an `update`, and `+N commits` when the version is the same: a `new commits` plugin, a plugin installed by commit and a standalone skill (those two have their short SHA as installed). It is empty when up to date.
- A leftover's name is the marketplace name, or the cache folder as `<marketplace>/<plugin>/<version>`. Its installed and available are empty, and what changed says which of the two it is.
- What changed summarizes from the commits and notes, in plain words, what a user would notice: new skills or commands, behavior changes, fixes. Skip CI, tests, translations and chores unless they're all there is. Call out anything breaking, removed or renamed, and any new hook, since hooks run on every session.

If there are old cache folders that are not leftovers yet, add one line under the report: how many there are, that I can remove them by running this again in a new session or after `/reload-plugins` and saying that I restarted or reloaded, and that Claude Code deletes them itself 14 days after an update.

- **With the inline widget tool** (`show_widget`): call it with the template below, `__DATA__` replaced by the rows as `["name","installed","available","status","what changed"],`. The template already follows the widget guidelines, so skip `read_me` unless `show_widget` refuses without it. Under it in chat, write only a one-line count per status, and the old-folders line above when it applies. Then stop and wait: the widget's button fills in my reply, as `Update a, b. Remove c`.
- **Otherwise**, a Markdown table of Plugin, Installed, Available and What changed, the available version in bold on `update` rows, with leftovers and failed fetches as a line each under it. Then ask me with the question tool what to update: multi-select, one option per plugin or standalone skill with something new, plus "None", split across questions when they don't fit in one. Ask which leftovers to remove as a separate question, after the updates are done, naming each folder or marketplace.

```html
<h2 class="sr-only">Installed plugins and skills, with the update available for each</h2>
<div id="g"></div>
<div id="a" style="display:flex;align-items:center;gap:12px;margin-top:12px">
<button id="s">Select all</button>
<button id="b">Apply selected ↗</button>
<span id="e" role="alert" style="font-size:13px;color:var(--text-danger)"></span>
</div>
<script>
const D=[__DATA__];
const P={update:'success','new commits':'warning',leftover:'neutral',failed:'danger'};
const el=(t,c,x)=>{const e=document.createElement(t);if(c)e.style.cssText=c;if(x!=null)e.textContent=x;return e};
const g=document.getElementById('g'),e=document.getElementById('e'),boxes=[];
D.forEach(([name,from,to,status,what])=>{
 const can=status in P&&status!='failed';
 const r=el(can?'label':'div','display:grid;grid-template-columns:20px minmax(0,1fr) auto;gap:12px;align-items:start;padding:10px 0;border-top:0.5px solid var(--border)'+(can?';cursor:pointer':''));
 const c=el(can?'input':'span');
 if(can){c.type='checkbox';c.checked=status=='update';c.k=status=='leftover'?'Remove':'Update';c.n=name;c.onchange=()=>{e.textContent='';sync()};boxes.push(c)}
 const m=el('div','word-break:break-word'),h=el('div','font-size:14px');
 h.append(el('span','font-family:var(--font-mono);font-weight:500',name),el('span','color:var(--text-secondary);margin-left:8px',to?from+(to[0]=='+'?' ':' → ')+to:from));
 m.append(h);if(what)m.append(el('div','font-size:13px;color:var(--text-secondary)',what));
 const p=P[status];
 r.append(c,m,el('span','font-size:12px;white-space:nowrap;color:var(--text-'+(p&&p!='neutral'?p:'secondary')+')'+(p?';padding:2px 8px;border-radius:var(--radius);background:var(--bg-'+p+')':''),status));
 g.append(r)});
if(!boxes.length)document.getElementById('a').style.display='none';
const s=document.getElementById('s'),sync=()=>s.textContent=boxes.every(c=>c.checked)?'Clear all':'Select all';
s.onclick=()=>{const v=!boxes.every(c=>c.checked);boxes.forEach(c=>c.checked=v);e.textContent='';sync()};
sync();
document.getElementById('b').onclick=()=>{
 const t=['Update','Remove'].map(k=>[k,boxes.filter(c=>c.checked&&c.k==k).map(c=>c.n)]).filter(x=>x[1].length).map(x=>x[0]+' '+x[1].join(', ')).join('. ');
 if(!t){e.textContent='Pick at least one first';return}
 sendPrompt(t)};
</script>
```

## 3. Update

For each one I pick:

- `update`: `claude plugin marketplace update <marketplace>`, then `claude plugin update <name>@<marketplace> --scope <scope>`.
- `new commits`: the same two commands. If the second reports no update, run `claude plugin uninstall <name>@<marketplace> --scope <scope> --keep-data` and `claude plugin install <name>@<marketplace> --scope <scope>`.
- Standalone skill: `git -C <folder> pull --ff-only`. If it doesn't fast-forward, stop and tell me why instead of forcing it.
- Leftover: `claude plugin marketplace remove <name>` for a marketplace. Delete a cache folder, and only one that is inside `~/.claude/plugins/cache/` and was in the report.

If a command asks to confirm a marketplace-declared command, show me that command and wait for my yes. Never pass `-y` or `--accept-command` for me.

If anything was updated, record it, so the next run can tell a new session from this one:

```bash
bash "${CLAUDE_SKILL_DIR}/check.sh" updated "${CLAUDE_SESSION_ID}" "${CLAUDE_PLUGIN_DATA}"
```

## 4. Finish

Re-read `installed_plugins.json` to confirm the new versions. Then report in one line what was updated or removed, and what failed and why. If anything was updated, add how to load it: type `/reload-plugins`, or start a new session where that command isn't available. A full restart of Claude Code is not needed.

Say that once. If I carry on in this session afterwards, assume I reloaded: don't repeat the advice. Check the loaded version in `installed_plugins.json` instead, and if I ask to clear old folders, treat them as leftovers.
