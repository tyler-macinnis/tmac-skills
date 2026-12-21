---
name: commands
description: Report every slash command and skill available in this session, grouped by where it comes from
argument-hint: "[full] [filter]"
disable-model-invocation: true
allowed-tools:
  - Bash(bash "${CLAUDE_SKILL_DIR}/list.sh" *)
---

Give me a report of every slash command and skill I can use in this session. Read only: change nothing. Speed matters: one script run, then the report, with no other searching or reading.

Arguments: "$ARGUMENTS". A leading `full` adds each entry's description. The rest is a filter: list only entries whose name or description contains it, ignoring case (a plugin name matches all of that plugin's).

## Data

Run `list.sh`, next to this file, once with the Bash tool, from the project folder, giving it the filter (`""` for none), then `full` if I asked for it:

```bash
bash "${CLAUDE_SKILL_DIR}/list.sh" ""
bash "${CLAUDE_SKILL_DIR}/list.sh" "review" full
```

It reads every skill and command file Claude Code loads here, including the ones hidden from you, then the built-in commands (such as `/doctor`) from the Claude Code docs, and prints one line per group, already sorted and in order:

```text
["group","/prefix:",[["name","argument-hint",you_only],...]],
```

With `full`, each entry has a fourth item: its description.

Use its lines as they are: don't reword or check them. Add only the skills in your own context that it did not print, in the same form: `you_only` 1 if the description says only the user can start it, the same filter applied, and with `full` the first sentence of its description, shortened to about the length of the ones the script prints:

- `anthropic-skills:*` ones go in **From your Claude account** (prefix `/anthropic-skills:`), which comes after **This project** and **User** and before the plugins.
- the rest, which come from no file, go at the end of the last group, **Built into Claude Code** (prefix `/`), which you start if the script printed none.

## Report

The report is the inventory alone: don't explain where you placed entries or why.

- **With the inline widget tool** (`show_widget`): call it with the template below, `__DATA__` replaced by the group lines. The template already follows the widget guidelines, so skip `read_me` unless `show_widget` refuses without it. Under it in chat, write only a summary line (the total and the count per group) and a note that the built-in commands come from the docs for the latest Claude Code, so a few may not be available here; if the script said it could not read the docs, the note says that instead and that typing `/` shows them.
- **Otherwise**, in Markdown: the summary line, one `##` heading per group, then the note. A command is its prefix and name (`/superpowers:brainstorming`). Without `full`, each group is one line of comma-separated commands, "(you only)" after the `you_only` ones. With `full`, it is a table of Command, Arguments and What it does, "(you only)" ending that last column.

```html
<h2 class="sr-only">Commands and skills you can run, grouped by where they come from</h2>
<input id="q" type="search" placeholder="Filter" aria-label="Filter commands" style="width:100%;margin:0 0 8px">
<div id="g"></div>
<script>
const D=[__DATA__];
const g=document.getElementById('g'),q=document.getElementById('q');
const el=(t,c,x)=>{const e=document.createElement(t);if(c)e.style.cssText=c;if(x!=null)e.textContent=x;return e};
const full=D.some(x=>x[2].some(r=>r[3]));
const td='padding:4px 8px 4px 0;vertical-align:top;';
const secs=D.map(([name,pre,rows])=>{
 const d=el('details','border-top:0.5px solid var(--border);padding:8px 0'),s=el('summary','cursor:pointer;font-size:15px;font-weight:500');
 const t=el('table','width:100%;table-layout:fixed;border-collapse:collapse;font-size:13px;margin-top:8px'),h=el('tr');
 [['Command',full?'34%':'50%'],['Arguments',full?'18%':'30%'],[full?'What it does':'','']].forEach(([x,w])=>h.append(el('th',td+'width:'+w+';text-align:left;font-weight:500;color:var(--text-secondary)',x)));
 t.append(h);
 const trs=rows.map(r=>{const tr=el('tr','border-top:0.5px solid var(--border)');
  tr.append(el('td',td+'font-family:var(--font-mono);word-break:break-all',pre+r[0]),el('td',td+'color:var(--text-secondary);word-break:break-word',r[1]),el('td',td,(r[3]||'')+(r[2]?' (you only)':'')));
  tr.k=(pre+r[0]+' '+(r[3]||'')).toLowerCase();t.append(tr);return tr});
 d.append(s,t);g.append(d);return {name,d,s,trs}});
function f(){const v=q.value.trim().toLowerCase();
 secs.forEach(x=>{let n=0;x.trs.forEach(tr=>{const m=!v||tr.k.includes(v);tr.style.display=m?'':'none';n+=m});
  x.s.textContent=x.name+' ('+n+')';x.d.style.display=n?'':'none';if(v)x.d.open=n>0})}
q.oninput=f;f();
</script>
```
