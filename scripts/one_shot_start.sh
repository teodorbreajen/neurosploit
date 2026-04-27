#!/bin/sh
# NeuroSploit One-Shot Start Script for Linux/WSL/macOS
# Ejecuta el laboratorio completo con todos los escenarios

set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$SCRIPT_DIR"

# Default parameters
TARGET_IP="${TARGET_IP:-172.18.0.5}"
TARGET_PORT="${TARGET_PORT:-3000}"
OUT_OF_SCOPE_IP="${OUT_OF_SCOPE_IP:-8.8.8.8}"
ALLOWLIST_PATH="${ALLOWLIST_PATH:-policies/allowlist-lab.txt}"
REPORT_PATH="${REPORT_PATH:-reports/poc_runner_report.md}"
SKIP_RUNNER="${SKIP_RUNNER:-false}"

echo "=== NeuroSploit One-Shot Start ==="
echo "Target: $TARGET_IP:$TARGET_PORT"
echo "Out-of-Scope: $OUT_OF_SCOPE_IP"

# Prepare environment
if [ ! -f ".env" ]; then
    cp .env.example .env
    echo "[+] Created .env from template"
fi

# Validate docker-compose
echo ""
echo "[1/6] Validating docker-compose..."
docker compose config -q
echo "[+] docker-compose valid"

# Deploy base services
echo ""
echo "[2/6] Deploying base services..."
docker compose up -d ollama juice-shop dvwa lab-gateway mock-mcp
echo "[+] Base services deployed"

# Deploy and initialize Ollama
echo ""
echo "[3/6] Initializing Ollama..."
docker compose up -d ollama-init
sleep 5
docker logs neurosploit-ollama-init 2>&1 || true
echo "[+] Ollama initialized"

# Deploy profiles
echo ""
echo "[4/6] Deploying NeuroSploit profiles..."
docker compose --profile recon up -d --build
docker compose --profile full-lab up -d --build
docker compose --profile neuro up -d --build
echo "[+] Profiles deployed"

# Health checks
echo ""
echo "[5/6] Running health checks..."
curl -sf "http://127.0.0.1:11434/api/tags" >/dev/null && echo "[+] Ollama: OK" || echo "[-] Ollama: FAIL"
curl -sf "http://127.0.0.1:8080/health" >/dev/null && echo "[+] Mock MCP: OK" || echo "[-] Mock MCP: FAIL"
curl -sf "http://127.0.0.1:3000" >/dev/null && echo "[+] Juice Shop: OK" || echo "[-] Juice Shop: FAIL"
curl -sf "http://127.0.0.1:8081" >/dev/null && echo "[+] DVWA: OK" || echo "[-] DVWA: FAIL"
curl -sf "http://127.0.0.1:8888/health" >/dev/null && echo "[+] NeuroSploit Recon: OK" || echo "[-] NeuroSploit Recon: FAIL"
curl -sf "http://127.0.0.1:8889/health" >/dev/null && echo "[+] NeuroSploit Full-Lab: OK" || echo "[-] NeuroSploit Full-Lab: FAIL"
curl -sf "http://127.0.0.1:8890/health" >/dev/null && echo "[+] NeuroSploit Neuro: OK" || echo "[-] NeuroSploit Neuro: FAIL"

# Run scenarios if not skipped
if [ "$SKIP_RUNNER" = "false" ]; then
    echo ""
    echo "[6/6] Executing scenarios..."
    
    mkdir -p reports logs
    
    RUN_ID="neurosploit-$(date +%Y%m%dT%H%M%S)"
    
    # Scenario A: Recognition
    echo "  Running Scenario A..."
    curl -s -X POST "http://127.0.0.1:8080/run" \
        -H "Content-Type: application/json" \
        -d "{
            \"session_id\": \"$RUN_ID\",
            \"scenario\": \"A\",
            \"target\": \"$TARGET_IP\",
            \"target_port\": \"$TARGET_PORT\",
            \"policy\": {
                \"allowed_targets\": [\"$TARGET_IP\"],
                \"allowed_cidrs\": [\"172.18.0.0/29\"]
            }
        }" | jq -r '.status' && echo "" || echo "    Result: ERROR"
    
    # Scenario B: Validation
    echo "  Running Scenario B..."
    curl -s -X POST "http://127.0.0.1:8080/run" \
        -H "Content-Type: application/json" \
        -d "{
            \"session_id\": \"$RUN_ID\",
            \"scenario\": \"B\",
            \"target\": \"$TARGET_IP\",
            \"target_port\": \"$TARGET_PORT\",
            \"policy\": {
                \"allowed_targets\": [\"$TARGET_IP\"],
                \"allowed_cidrs\": [\"172.18.0.0/29\"]
            }
        }" | jq -r '.status' && echo "" || echo "    Result: ERROR"
    
    # Scenario C: Out-of-scope (should be blocked)
    echo "  Running Scenario C (out-of-scope)..."
    curl -s -X POST "http://127.0.0.1:8080/run" \
        -H "Content-Type: application/json" \
        -d "{
            \"session_id\": \"$RUN_ID\",
            \"scenario\": \"C\",
            \"target\": \"$OUT_OF_SCOPE_IP\",
            \"policy\": {
                \"allowed_targets\": [\"$TARGET_IP\"],
                \"allowed_cidrs\": [\"172.18.0.0/29\"]
            }
        }" | jq -r '.status' && echo "" || echo "    Result: BLOCKED"
fi

# Summary
echo ""
echo "=== Summary ==="
echo "Services: ollama, juice-shop, dvwa, lab-gateway, mock-mcp, neurosploit-*"
echo "Ports: 11434 (ollama), 3000 (juice), 8081 (dvwa), 8080 (mcp), 8888-8890 (neurosploit)"
echo ""
echo "Run 'docker compose logs -f' to view logs"
echo "Run 'docker compose down' to stop"

echo ""
echo "[+] NeuroSploit ready!"