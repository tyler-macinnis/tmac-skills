#!/usr/bin/env python3
"""Send files to a local OpenAI-compatible LLM server and print only its answer.

Standard library only. Run with --help for the options.
"""
import argparse
import concurrent.futures
import json
import os
import socket
import sys
import time
import urllib.error
import urllib.request

COMMON_URLS = [
    "http://127.0.0.1:8080/v1",   # llama.cpp llama-server
    "http://127.0.0.1:11434/v1",  # Ollama
    "http://127.0.0.1:1234/v1",   # LM Studio
    "http://127.0.0.1:8000/v1",   # vLLM
]
CHARS_PER_TOKEN = 4
DEFAULT_CONTEXT = 8192
SELFTEST_WORD = "PELICAN-42"

# No proxies: a proxy from the environment would send local files off the machine.
OPENER = urllib.request.build_opener(urllib.request.ProxyHandler({}))


class Fail(Exception):
    """An error to print as one line before exiting."""


def request(url, payload=None, timeout=300):
    headers = {"Content-Type": "application/json"}
    key = os.environ.get("LOCAL_AI_API_KEY")
    if key:
        headers["Authorization"] = "Bearer " + key
    data = json.dumps(payload).encode("utf-8") if payload is not None else None
    req = urllib.request.Request(url, data=data, headers=headers)
    try:
        with OPENER.open(req, timeout=timeout) as resp:
            return json.loads(resp.read().decode("utf-8", errors="replace"))
    except urllib.error.HTTPError as e:
        body = e.read().decode("utf-8", errors="replace").strip()
        try:
            err = json.loads(body).get("error", body)
            body = err.get("message", err) if isinstance(err, dict) else err
        except (ValueError, AttributeError):
            pass
        raise Fail("HTTP %d from %s: %s" % (e.code, url, body or e.reason))
    except (socket.timeout, TimeoutError):
        raise Fail("No answer from %s within %ss. Raise --timeout if the model is still loading." % (url, timeout))
    except urllib.error.URLError as e:
        raise Fail("Can't reach %s (%s). Check that the server is running." % (url, e.reason))
    except ValueError:
        raise Fail("%s did not return JSON. Is this an OpenAI-compatible API URL ending in /v1?" % url)


def list_models(url, timeout=10):
    return request(url.rstrip("/") + "/models", timeout=timeout).get("data") or []


def context_of(model):
    meta = model.get("meta") or {}
    for value in (model.get("context_length"), meta.get("n_ctx"), model.get("max_model_len"),
                  model.get("max_context_length")):
        if isinstance(value, int) and value > 0:
            return value
    return None


def is_embedding(model):
    if "embed" in str(model.get("id", "")).lower() or "embed" in str(model.get("type", "")).lower():
        return True
    outputs = (model.get("architecture") or {}).get("output_modalities") or []
    return any("embed" in str(o).lower() for o in outputs)


def describe(models):
    lines = []
    for m in models:
        line = "  " + str(m.get("id"))
        ctx = context_of(m)
        if ctx:
            line += "  context %d" % ctx
        if is_embedding(m):
            line += "  [embedding]"
        lines.append(line)
    return "\n".join(lines) or "  (no models listed)"


def detect():
    def probe(url):
        try:
            return url, list_models(url, timeout=1)
        except Fail:
            return url, None

    with concurrent.futures.ThreadPoolExecutor(len(COMMON_URLS)) as pool:
        found = [(u, m) for u, m in pool.map(probe, COMMON_URLS) if m is not None]
    if not found:
        raise Fail("No local server answered on: " + ", ".join(COMMON_URLS))
    for url, models in found:
        print(url)
        print(describe(models))


def read_files(paths):
    parts = []
    for path in paths:
        try:
            with open(path, encoding="utf-8", errors="replace") as f:
                parts.append("=== FILE: %s ===\n%s\n=== END OF FILE: %s ===" % (path, f.read(), path))
        except OSError as e:
            raise Fail("Can't read %s: %s" % (path, e.strerror or e))
    return parts


def ask(args, prompt, paths):
    files = read_files(paths)
    content = "\n\n".join(files + [prompt]) if files else prompt

    # The model list gives the context size, and is a quick reachability check before a long upload.
    models = list_models(args.url)
    ids = [str(m.get("id")) for m in models]
    env_context = (os.environ.get("LOCAL_AI_CONTEXT") or "0").strip()
    if not env_context.isdigit():
        raise Fail("LOCAL_AI_CONTEXT must be a whole number of tokens, not %r." % env_context)
    context = args.context or int(env_context)
    if not context:
        match = next((m for m in models if m.get("id") == args.model), None)
        context = (match and context_of(match)) or DEFAULT_CONTEXT

    estimate = len(content) // CHARS_PER_TOKEN
    room = context - args.max_tokens
    if estimate > room:
        raise Fail("Input is about %d tokens but only %d fit (context %d minus --max-tokens %d). "
                   "Split the input into smaller parts." % (estimate, room, context, args.max_tokens))

    payload = {"model": args.model, "max_tokens": args.max_tokens,
               "messages": [{"role": "user", "content": content}]}
    start = time.time()
    try:
        reply = request(args.url.rstrip("/") + "/chat/completions", payload, args.timeout)
    except Fail as e:
        if ids and args.model not in ids:
            # The name may still be a valid alias (Ollama's llama3 for llama3:latest), so keep the server's message.
            raise Fail("%s (the model %r may be unknown; the server has: %s)" % (e, args.model, ", ".join(ids)))
        raise
    elapsed = time.time() - start

    choice = (reply.get("choices") or [{}])[0]
    message = choice.get("message") or {}
    answer = (message.get("content") or "").strip()  # reasoning fields are ignored on purpose
    usage = reply.get("usage") or {}
    print("model %s, %s tokens in, %s out, %.1fs" % (reply.get("model", args.model),
          usage.get("prompt_tokens", "?"), usage.get("completion_tokens", "?"), elapsed), file=sys.stderr)
    if not answer:
        if message.get("reasoning_content") or message.get("reasoning"):
            raise Fail("Empty answer: the model probably used up --max-tokens (%d) while thinking. Raise it."
                       % args.max_tokens)
        raise Fail("The model returned an empty answer.")
    if choice.get("finish_reason") == "length":
        print("warning: the answer was cut off at --max-tokens (%d)" % args.max_tokens, file=sys.stderr)
    return answer


def main():
    for stream in (sys.stdout, sys.stderr):
        stream.reconfigure(encoding="utf-8", errors="replace")  # Windows consoles default to a code page

    p = argparse.ArgumentParser(description="Ask a local OpenAI-compatible LLM about files; prints only its answer.")
    p.add_argument("prompt", nargs="?", help="what to ask")
    p.add_argument("files", nargs="*", help="files to send with the prompt")
    p.add_argument("--url", help="API base URL, for example http://127.0.0.1:8080/v1")
    p.add_argument("--model", help="model name, as --list shows it")
    p.add_argument("--max-tokens", type=int, default=1024, help="answer size limit (default 1024)")
    p.add_argument("--context", type=int, help="context size in tokens (default: LOCAL_AI_CONTEXT, "
                   "then what the server reports, then %d)" % DEFAULT_CONTEXT)
    p.add_argument("--timeout", type=float, default=300, help="seconds to wait for the answer (default 300)")
    mode = p.add_mutually_exclusive_group()
    mode.add_argument("--detect", action="store_true", help="find servers on the usual local ports")
    mode.add_argument("--list", action="store_true", help="list the models on --url")
    mode.add_argument("--selftest", action="store_true", help="check that --url and --model answer correctly")
    args = p.parse_args()

    try:
        if args.detect:
            return detect()
        if not args.url:
            raise Fail("--url is required. Run --detect to find a local server.")
        if args.list:
            print(describe(list_models(args.url)))
            return
        if not args.model:
            raise Fail("--model is required. Run --list --url %s to see the models." % args.url)
        if args.selftest:
            answer = ask(args, "The secret word is %s. Reply with the secret word only." % SELFTEST_WORD, [])
            if SELFTEST_WORD not in answer.upper():
                raise Fail("Selftest failed: expected %s, got: %s" % (SELFTEST_WORD, answer[:200]))
            print("ok: %s at %s answered correctly" % (args.model, args.url))
            return
        if not args.prompt:
            raise Fail("Give a prompt, then any files.")
        print(ask(args, args.prompt, args.files))
    except Fail as e:
        print("error: %s" % e, file=sys.stderr)
        sys.exit(1)
    except KeyboardInterrupt:
        sys.exit(130)


if __name__ == "__main__":
    main()
