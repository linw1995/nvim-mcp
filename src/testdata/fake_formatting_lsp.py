#!/usr/bin/env python3
"""Fake LSP server returning `result: null` for formatting requests."""
import json
import sys


def send(msg):
    body = json.dumps(msg).encode()
    sys.stdout.buffer.write(b"Content-Length: %d\r\n\r\n" % len(body) + body)
    sys.stdout.buffer.flush()


def recv():
    length = 0
    while True:
        line = sys.stdin.buffer.readline().strip()
        if not line:
            break
        if line.lower().startswith(b"content-length"):
            length = int(line.split(b":")[1])
    return json.loads(sys.stdin.buffer.read(length)) if length else None


while True:
    msg = recv()
    if msg is None or msg.get("method") == "exit":
        break
    if "id" not in msg:
        continue
    method = msg["method"]
    if method == "initialize":
        result = {"capabilities": {
            "documentFormattingProvider": True,
            "documentRangeFormattingProvider": True,
        }}
    elif method in ("shutdown", "textDocument/formatting", "textDocument/rangeFormatting"):
        result = None
    else:
        continue
    send({"jsonrpc": "2.0", "id": msg["id"], "result": result})
