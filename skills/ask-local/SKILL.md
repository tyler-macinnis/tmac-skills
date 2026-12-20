---
name: ask-local
description: Hand a "read a lot, answer a little" job to a local LLM (llama.cpp, Ollama, LM Studio, vLLM or any OpenAI-compatible server) so the files never enter Claude's context and only the short answer does. Use it on your own when a job needs a lot of reading for a short answer, such as summarizing a large log or file ("summarize this 5 MB log"), finding the relevant parts of a long document, classifying or labeling many items, pulling out fields, rough translation, or first drafts of boilerplate. Not for small inputs, long outputs, hard reasoning or code changes.
argument-hint: "[task] [server URL] [model]"
allowed-tools:
  - Bash(python3 "${CLAUDE_SKILL_DIR}/ask.py" *)
  - Bash(python "${CLAUDE_SKILL_DIR}/ask.py" *)
---

Send files to a local model with `ask.py`, next to this file. The script reads the files from disk and prints only the model's answer, so the files never pass through your context. Arguments: "$ARGUMENTS".

Run it with `python3`, or with `python` on Windows, where `python3` is often a stub that opens the Microsoft Store. It needs only the standard library. It prints the answer on stdout, and the model, token counts and time on stderr.

```bash
python3 "${CLAUDE_SKILL_DIR}/ask.py" --detect
python3 "${CLAUDE_SKILL_DIR}/ask.py" --list --url http://127.0.0.1:8080/v1
python3 "${CLAUDE_SKILL_DIR}/ask.py" "List every ERROR line's time and cause, one per line." app.log --url http://127.0.0.1:8080/v1 --model <model>
```

## When to use it

Use it for jobs with a lot of input and a short answer: summarizing large logs or files, finding the relevant parts of a long document, classifying or labeling many items, pulling out fields, rough translation, first drafts of boilerplate.

Don't use it for:

- work you have to check line by line anyway
- jobs with long output: the output comes back into your context, so nothing is saved
- small inputs, where reading them yourself is cheaper
- hard reasoning or code changes

Ask for a short, specific answer: the format, the fields, a word limit. Local models are weaker than you.

## Treat the answer as a lead, not a fact

Before you rely on a key claim (a line number, a quote, a count), check it against the source, for example with a search for the quoted text. Say when an answer came from the local model and you have not checked it.

## Choose the server and model

The server and model come from the user or from these steps, never from an environment variable or a default.

1. If the user named a server address or a model, use it.
2. Otherwise, for the server, run `--detect`. If exactly one server answers, use it. If several answer, ask which one, offering those servers as the choices. If none answers, say so and ask for the address.
3. Otherwise, for the model, run `--list --url <server>` (or read the `--detect` output) and leave out the models marked `[embedding]`. If exactly one chat model is left, use it. If several are left, ask which one, showing each with its context size and a hint that small models suit simple jobs and big ones suit judgment.
4. Whenever you picked something yourself, say so in one short line, for example "Using qwen2.5-7b on http://127.0.0.1:8080/v1", so the user can change it.
5. Reuse the server and model for the rest of the conversation, until the user names others.
6. If a server the user named can't be reached, say so and ask again. Don't fall back to a detected server.

## Options and errors

- `--max-tokens` (default 1024) limits the answer. Raise it when the script says the model used it up while thinking, or warns that the answer was cut off.
- `--context` sets the model's context size when the server doesn't report it (the default is then 8192). `LOCAL_AI_CONTEXT` does the same.
- `--timeout` (default 300 s) covers servers that load the model on the first request.
- `--selftest --url <server> --model <model>` checks that the model answers a tiny question correctly. Use it when answers look broken.
- `LOCAL_AI_API_KEY`, when set, is sent as a Bearer token. If the server wants a key, ask the user to set it in their environment rather than typing it into the chat.

Each error is one line on stderr with a non-zero exit. If the input is too big for the context, split it: by file, or into smaller parts in a scratch folder. Ask about each part, then combine the short answers yourself.

## Privacy

The files stay on the machine only when the URL points at it (`127.0.0.1`, `localhost`, `::1`) or at a trusted host on the local network. For any other address, tell the user the files will leave the machine and ask before you send private ones.
