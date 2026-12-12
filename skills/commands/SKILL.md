---
name: commands
description: Report every slash command and skill available in this session, grouped by where it comes from
argument-hint: "[full] [filter]"
disable-model-invocation: true
---

Give me a report of every slash command and skill I can use in this session. Read only: change nothing.

Arguments: "$ARGUMENTS". A leading `full` asks for full tables (see Report). The rest is a filter: list only entries whose name or description contains it, ignoring case.

## Sources

Start from the skills and commands listed in your own context. That list is not complete: skills with `disable-model-invocation: true` and commands without frontmatter are hidden from you, yet I can still type them. Find those, and every entry's `argument-hint`, in these files:

- `.claude/commands/*.md` and `.claude/skills/*/SKILL.md` in this project, and the same two in `~/.claude/` for my user-level ones
- `~/.claude/skills/synced/**/SKILL.md` for skills synced from my Claude account (they show as `anthropic-skills:*`)
- each enabled plugin's `commands/*.md` and `skills/*/SKILL.md`. A plugin is enabled in `enabledPlugins` in `~/.claude/settings.json` or this project's `.claude/settings.json` or `.claude/settings.local.json`, and its `installPath` is in `~/.claude/plugins/installed_plugins.json`. If its `.claude-plugin/plugin.json` sets `skills` or `commands` (one path or a list; a skills path can be one skill folder or a folder of them), look only in those paths.

Search rather than read file by file: one search per folder for lines starting with `argument-hint:` or `disable-model-invocation:` finds both. A skill or command file whose name is missing from your context is hidden too; open it for its `description`, or its first plain line if it has none.

## Groups

In this order: **This project**, **User**, **From your Claude account**, then one group per plugin named after the plugin, alphabetical, then **Built into Claude Code** for skills that come from no file. Leave out empty groups. Sort each group alphabetically, ignoring case.

Each entry is the command the way I type it (`/scout`, `/superpowers:brainstorming`), its `argument-hint` (blank if none), one plain line on what it does, and whether it is "you only": hidden from you, or its description says only the user can start it. Leave out built-in app commands such as `/clear` or `/model`.

## Report

The report is the inventory alone: don't explain where you placed entries or why.

- **With the inline widget tool** (`show_widget`): call its `read_me` (module `interactive`), then `show_widget` with the template below, `__DATA__` replaced by `[[group, [[command, arguments, description, you_only], ...]], ...]` as JSON, `you_only` 1 or 0. Use the template as is. Under it in chat, write only a summary line (the total and the count per group) and a note that typing `/` shows the built-in app commands.
- **Otherwise**, in Markdown: the summary line, one `##` heading per group, then the note. Without `full`, each group is one line of comma-separated command names. With `full`, it is a table of Command, Arguments and What it does. Put "(you only)" after those entries.

```html
<h2 class="sr-only">Commands and skills you can run, grouped by where they come from</h2>
<input id="q" type="search" placeholder="Filter by name or description" aria-label="Filter commands" style="width:100%;margin:0 0 8px">
<div id="g"></div>
<script>
const D=__DATA__;
const g=document.getElementById('g'),q=document.getElementById('q');
const el=(t,c,x)=>{const e=document.createElement(t);if(c)e.style.cssText=c;if(x!=null)e.textContent=x;return e};
const td='padding:4px 8px 4px 0;vertical-align:top;';
const secs=D.map(([name,rows])=>{
 const d=el('details','border-top:0.5px solid var(--border);padding:8px 0'),s=el('summary','cursor:pointer;font-size:15px;font-weight:500');
 const t=el('table','width:100%;table-layout:fixed;border-collapse:collapse;font-size:13px;margin-top:8px'),h=el('tr');
 [['Command','34%'],['Arguments','18%'],['What it does','48%']].forEach(([x,w])=>h.append(el('th',td+'width:'+w+';text-align:left;font-weight:500;color:var(--text-secondary)',x)));
 t.append(h);
 const trs=rows.map(r=>{const tr=el('tr','border-top:0.5px solid var(--border)');
  tr.append(el('td',td+'font-family:var(--font-mono);word-break:break-all',r[0]),el('td',td+'color:var(--text-secondary);word-break:break-word',r[1]),el('td',td,r[2]+(r[3]?' (you only)':'')));
  tr.k=(r[0]+' '+r[2]).toLowerCase();t.append(tr);return tr});
 d.append(s,t);g.append(d);return {name,d,s,trs}});
function f(){const v=q.value.trim().toLowerCase();
 secs.forEach(x=>{let n=0;x.trs.forEach(tr=>{const m=!v||tr.k.includes(v);tr.style.display=m?'':'none';n+=m});
  x.s.textContent=x.name+' ('+n+')';x.d.style.display=n?'':'none';if(v)x.d.open=n>0})}
q.oninput=f;f();
</script>
```
