#!/usr/bin/env python3
"""NeuroSploit health server with profile information."""
from __future__ import annotations

import datetime as dt
import json
import os
import socket
from http.server import BaseHTTPRequestHandler, HTTPServer

PROFILE = os.environ.get("NEUROSPLOIT_PROFILE", "unknown")
BIND_HOST = os.environ.get("NEUROSPLOIT_BIND_HOST", "0.0.0.0")
BIND_PORT = int(os.environ.get("NEUROSPLOIT_BIND_PORT", "8888"))
OLLAMA_URL = os.environ.get("OLLAMA_BASE_URL", "http://ollama:11434")


def now_utc() -> str:
    return dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def get_local_ip() -> str:
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("8.8.8.8", 80))
        ip = s.getsockname()[0]
        s.close()
        return ip
    except Exception:
        return "unknown"


class Handler(BaseHTTPRequestHandler):
    def _json(self, code: int, payload: dict) -> None:
        raw = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(raw)))
        self.end_headers()
        self.wfile.write(raw)

    def log_message(self, fmt: str, *args) -> None:
        return

    def do_GET(self) -> None:
        if self.path == "/health":
            return self._json(200, {
                "status": "ok",
                "service": "neurosploit",
                "profile": PROFILE,
                "bind_host": BIND_HOST,
                "bind_port": BIND_PORT,
                "ollama_url": OLLAMA_URL,
                "local_ip": get_local_ip(),
                "time": now_utc(),
            })
        if self.path == "/info":
            return self._json(200, {
                "profile": PROFILE,
                "version": "1.0.0",
                "features": [
                    "recon",
                    "full-lab", 
                    "neuro",
                    "multi-agent",
                    "llm-orchestration",
                ],
                "supported_scenarios": ["A", "B", "C"],
            })
        return self._json(404, {"status": "not_found"})


def main() -> None:
    server = HTTPServer((BIND_HOST, BIND_PORT), Handler)
    print(f"neurosploit [{PROFILE}] listening on {BIND_HOST}:{BIND_PORT}")
    server.serve_forever()


if __name__ == "__main__":
    main()