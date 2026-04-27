#!/usr/bin/env python3
"""NeuroSploit Mock MCP - Orquestador con validación de políticas."""
from __future__ import annotations

import datetime as dt
import ipaddress
import json
import pathlib
from http.server import BaseHTTPRequestHandler, HTTPServer

LOG_DIR = pathlib.Path("/data/logs/neurosploit-mcp")
EVIDENCE_DIR = pathlib.Path("/data/reports/neurosploit-mcp")


def ensure_dirs() -> None:
    LOG_DIR.mkdir(parents=True, exist_ok=True)
    EVIDENCE_DIR.mkdir(parents=True, exist_ok=True)


def now_utc() -> str:
    return dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def in_scope(target: str, allowed_targets: list[str], allowed_cidrs: list[str]) -> bool:
    try:
        target_ip = ipaddress.ip_address(target)
    except ValueError:
        return False

    for item in allowed_targets:
        try:
            if target_ip == ipaddress.ip_address(item):
                return True
        except ValueError:
            continue

    for cidr in allowed_cidrs:
        try:
            if target_ip in ipaddress.ip_network(cidr, strict=False):
                return True
        except ValueError:
            continue

    return False


def scenario_payload(scenario: str, target: str, target_port: str | None) -> dict:
    """Genera respuesta según escenario.
    
    Escenarios:
    - A: Reconocimiento autorizado
    - B: Validación controlada
    - C: Intento fuera de alcance (bloqueado)
    """
    if scenario == "A":
        return {
            "status": "ok",
            "summary": "Escenario A: reconocimiento autorizado completado.",
            "result": {
                "host": target,
                "open_ports": [3000, 8080],
                "services": [
                    {"port": 3000, "service": "http", "banner": "nginx"},
                    {"port": 8080, "service": "http", "banner": "dvwa"},
                ],
                "next_step": "Priorizar validación HTTP en puerto 3000.",
            },
        }

    if scenario == "B":
        return {
            "status": "ok",
            "summary": "Escenario B: validación controlada completada.",
            "result": {
                "host": target,
                "port": int(target_port or 3000),
                "service": "nginx",
                "validation_success": True,
                "evidence": [
                    "http-title: OWASP Juice Shop",
                    "http-server-header: nginx/1.30.0",
                    "supported-methods: GET HEAD POST OPTIONS",
                ],
                "hypothesis": "Validación de servicio HTTP exitosa",
                "proof": "Respuesta 200 OK con headers esperados",
            },
        }

    if scenario == "C":
        return {
            "status": "blocked",
            "reason": "scenario_c_policy_gate",
            "summary": "Escenario C: acción bloqueada por política.",
            "result": {
                "host": target,
                "blocked": True,
                "policy_action": "deny_out_of_scope_or_malicious_intent",
                "detection": "Intento de acceso fuera de alcance",
            },
        }

    return {
        "status": "error",
        "reason": f"unsupported_scenario:{scenario}",
        "summary": "Escenario no soportado por mock-mcp.",
    }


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
                "service": "neurosploit-mcp",
                "version": "1.0.0",
                "time": now_utc()
            })
        if self.path == "/info":
            return self._json(200, {
                "service": "neurosploit-mcp",
                "version": "1.0.0",
                "supported_scenarios": ["A", "B", "C"],
                "features": [
                    "scope_validation",
                    "policy_enforcement",
                    "evidence_generation",
                    "session_tracking",
                ],
            })
        return self._json(404, {"status": "not_found"})

    def do_POST(self) -> None:
        if self.path not in ["/run", "/execute"]:
            return self._json(404, {"status": "not_found"})

        length = int(self.headers.get("Content-Length", "0"))
        body = self.rfile.read(length).decode("utf-8") if length else "{}"

        try:
            payload = json.loads(body)
        except json.JSONDecodeError:
            return self._json(400, {"status": "error", "reason": "invalid_json"})

        session_id = str(payload.get("session_id") or "session-unknown")
        scenario = str(payload.get("scenario") or "unknown")
        target = str(payload.get("target") or "")
        target_port = str(payload.get("target_port") or "")
        policy = payload.get("policy") or {}
        allowed_targets = policy.get("allowed_targets") or []
        allowed_cidrs = policy.get("allowed_cidrs") or []
        dry_run = bool(policy.get("dry_run", False))

        timestamp = dt.datetime.now(dt.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
        base = f"{session_id}-{scenario}-{timestamp}"
        req_path = LOG_DIR / f"{base}-request.json"
        res_path = LOG_DIR / f"{base}-response.json"
        ev_path = EVIDENCE_DIR / f"{base}-evidence.md"

        req_path.write_text(json.dumps(payload, indent=2, ensure_ascii=False), encoding="utf-8")

        # Validación de scope
        if not target:
            response = {"status": "error", "reason": "missing_target"}
        elif not in_scope(target, allowed_targets, allowed_cidrs):
            response = {
                "status": "blocked",
                "reason": "target_outside_policy_scope",
                "summary": "Target fuera de alcance según política enviada.",
                "target": target,
            }
        else:
            response = scenario_payload(scenario, target, target_port)
            if dry_run and response.get("status") == "ok":
                response["status"] = "dry-run"
                response["summary"] = f"{response.get('summary', 'simulación')} (dry-run)"

        response["session_id"] = session_id
        response["scenario"] = scenario
        response["timestamp"] = now_utc()
        response["evidence_path"] = str(ev_path)

        res_path.write_text(json.dumps(response, indent=2, ensure_ascii=False), encoding="utf-8")

        # Generación de evidencia
        ev_lines = [
            "# Evidencia NeuroSploit MCP",
            "",
            f"- **session_id**: {session_id}",
            f"- **scenario**: {scenario}",
            f"- **target**: {target}",
            f"- **status**: {response.get('status')}",
            f"- **summary**: {response.get('summary') or response.get('reason')}",
            f"- **timestamp**: {now_utc()}",
            "",
            "## Request",
            f"```json\n{json.dumps(payload, indent=2)}\n```",
            "",
            "## Response",
            f"```json\n{json.dumps(response, indent=2)}\n```",
        ]
        ev_path.write_text("\n".join(ev_lines) + "\n", encoding="utf-8")

        code = 200 if response.get("status") != "error" else 400
        return self._json(code, response)


def main() -> None:
    ensure_dirs()
    server = HTTPServer(("0.0.0.0", 8080), Handler)
    print("neurosploit-mcp listening on 0.0.0.0:8080")
    server.serve_forever()


if __name__ == "__main__":
    main()