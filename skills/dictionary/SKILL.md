---
name: dictionary
description: Use when the user asks what something is called or what a term means, asks to add something to their dictionary, or when finishing a task in which they described something in a roundabout way or used a word of their own with a specific meaning
argument-hint: "[term or description]"
allowed-tools:
  - Read(~/dictionary.md)
  - Edit(~/dictionary.md)
  - Read(~/.claude/CLAUDE.md)
---

Keep my dictionary, so we understand each other better over time. It goes both ways: **my words**, so you know what I mean by them, and **words to know**, the precise names for things I described the long way, so I can use them. It is `~/dictionary.md`, one file for all my projects.

Term or description: "$ARGUMENTS". If a task is still in progress, finish it first.

## 1. Pick the terms

When I typed the command with an argument, take the terms it names or describes. Otherwise, go through this conversation for both kinds:

- **My words**: a word or phrase of mine whose meaning you couldn't get from its usual sense: my shorthand ("ship it"), my name for something I work with, or an everyday word I use in a narrower way. Take one once the conversation settles what I mean: I said it, I corrected you, or I confirmed how you read it.
- **Words to know**: the established name for something I described in a roundabout way ("the little popup that goes away" is a *toast*), called by the wrong name, or asked the name or meaning of. It's a name people in that field would recognize, and one I could use on another project.

Words I used in their usual sense stay out: we both know them. Most conversations give zero to three terms. With none, say so in one line and leave the file alone.

## 2. Write them

Read the file first with the Read tool, not a shell command: Edit needs that read, and it's the one read of the file this skill may do without asking me. If it doesn't exist, start it with:

```markdown
# Dictionary

## My words

What I mean when I use these words.

## Words to know

Precise names for things I described the long way. I can use them to say exactly what I mean.
```

Each term is a `###` heading in its section, without a leading *the* or *a*, in A to Z order, then its meaning in one or two plain sentences, then these lines:

```markdown
### Ship it

Commit the change, push it and open a pull request. I do the merging myself.

- **I said:** "looks good, ship it"

### Toast

A small message that pops up for a few seconds, usually in a corner, then goes away on its own without blocking anything.

- **I said:** "the little Saved! box that pops up in the corner"
- **Ask like:** "Show a toast for three seconds when the save finishes."
- **Not:** a *modal*, which blocks the page until you close it.
```

- **I said** quotes my words from this conversation. A word to know that I named myself has none.
- **Ask like** and **Not** are for words to know. **Ask like** is a request I could make with the term. Add a **Not** line only when another term is easy to mix up with it: name that term and say how they differ.
- When a word to know means different things in different fields, add the field to the heading: `### Hook (Git)`.

A term that's already there gets no second entry. If I described it the long way again, add my new words to its **I said** line. If I now use one of my words differently, update its meaning and replace its **I said** quote with my new words.

Change only the entries you add or update: I may edit the file myself.

## 3. Report

The report is one line per term (the term in bold, its section and its meaning in a few words, with "(already there)" after one I described the long way again), then the file's path. Add one more line only when you added to my words and my `~/.claude/CLAUDE.md` has no `@~/dictionary.md` line: adding it lets you read my words at the start of every session.
