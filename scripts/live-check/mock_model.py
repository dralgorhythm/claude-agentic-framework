#!/usr/bin/env python3
"""Scripted stand-in for the model: asks Claude Code to run one Bash command, then stops.

Usage: mock_model.py PORT COMMAND LOG
No account or real API key is needed. LOG gets one JSON line per request.
"""
import http.server
import json
import sys

PORT, COMMAND, LOG = int(sys.argv[1]), sys.argv[2], sys.argv[3]


class Handler(http.server.BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def reply(self, kind, body):
        self.send_response(200)
        self.send_header("content-type", kind)
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        self.reply("application/json", b"{}")

    do_HEAD = do_GET

    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers.get("content-length", 0))) or b"{}")
        if "messages" not in self.path or "count_tokens" in self.path:
            return self.reply("application/json", b'{"input_tokens":1}')
        text = json.dumps(body)
        with open(LOG, "a") as log:
            log.write(json.dumps({"task_tools": "TaskCreate" in text}) + "\n")
        has_bash = any(t.get("name") == "Bash" for t in body.get("tools", []))
        ask = has_bash and '"tool_result"' not in json.dumps(body.get("messages", []))
        if ask:
            block = {"type": "tool_use", "id": "toolu_1", "name": "Bash", "input": {}}
            delta = {"type": "input_json_delta", "partial_json": json.dumps({"command": COMMAND, "description": "live check"})}
        else:
            block, delta = {"type": "text", "text": ""}, {"type": "text_delta", "text": "done"}
        events = [
            {"type": "message_start", "message": {
                "id": "msg_1", "type": "message", "role": "assistant", "model": body.get("model"), "content": [],
                "stop_reason": None, "stop_sequence": None, "usage": {"input_tokens": 1, "output_tokens": 1}}},
            {"type": "content_block_start", "index": 0, "content_block": block},
            {"type": "content_block_delta", "index": 0, "delta": delta},
            {"type": "content_block_stop", "index": 0},
            {"type": "message_delta", "delta": {"stop_reason": "tool_use" if ask else "end_turn", "stop_sequence": None},
             "usage": {"output_tokens": 1}},
            {"type": "message_stop"},
        ]
        self.reply("text/event-stream", "".join(f"event: {e['type']}\ndata: {json.dumps(e)}\n\n" for e in events).encode())


http.server.ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
