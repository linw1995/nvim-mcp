#!/usr/bin/env python3
"""Fake LSP server returning `result: null` for every request.

Used to verify that nvim-mcp normalizes spec-legal null results instead
of failing NvimExecuteLuaResult parsing.
"""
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


ALL_PROVIDERS = {
    "hoverProvider": True,
    "definitionProvider": True,
    "declarationProvider": True,
    "typeDefinitionProvider": True,
    "implementationProvider": True,
    "referencesProvider": True,
    "documentSymbolProvider": True,
    "workspaceSymbolProvider": True,
    "codeActionProvider": True,
    "renameProvider": True,
    "documentFormattingProvider": True,
    "documentRangeFormattingProvider": True,
    "callHierarchyProvider": True,
    "typeHierarchyProvider": True,
}

while True:
    msg = recv()
    if msg is None or msg.get("method") == "exit":
        break
    if "id" not in msg:
        continue
    if msg["method"] == "initialize":
        result = {"capabilities": ALL_PROVIDERS}
    else:
        result = None
    send({"jsonrpc": "2.0", "id": msg["id"], "result": result})
