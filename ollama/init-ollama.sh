#!/bin/sh
# NeuroSploit initialization script for Ollama models

set -eu

OLLAMA_HOST="${OLLAMA_HOST:-http://ollama:11434}"
RECON_MODEL="${OLLAMA_RECON_MODEL:-neurosploit-recon}"
FULL_MODEL="${OLLAMA_FULL_MODEL:-neurosploit-full}"
NEURO_MODEL="${OLLAMA_NEURO_MODEL:-neurosploit-neuro}"
RECON_BASE="${OLLAMA_RECON_BASE:-qwen2.5:7b-instruct}"
FULL_BASE="${OLLAMA_FULL_BASE:-qwen2.5:14b-instruct}"
NEURO_BASE="${OLLAMA_NEURO_BASE:-qwen2.5:7b-instruct}"

wait_for_ollama() {
    echo "Esperando a Ollama en ${OLLAMA_HOST}..."
    for i in $(seq 1 60); do
        if curl -s "${OLLAMA_HOST}/api/tags" >/dev/null 2>&1; then
            echo "Ollama disponible"
            return 0
        fi
        sleep 5
    done
    echo "Timeout esperando a Ollama"
    return 1
}

create_model() {
    local MODEL_NAME="$1"
    local BASE_MODEL="$2"
    local SYSTEM_PROMPT="$3"
    
    echo "Creando modelo ${MODEL_NAME} desde ${BASE_MODEL}..."
    
    # Check if base model exists
    if ! curl -s "${OLLAMA_HOST}/api/tags" | grep -q "\"${BASE_MODEL}\""; then
        echo "Descargando ${BASE_MODEL}..."
        ollama pull "${BASE_MODEL}" || echo "Warning: could not pull ${BASE_MODEL}"
    fi
    
    # Create Modelfile
    local MODELFILE="/tmp/Modelfile.${MODEL_NAME}"
    cat > "${MODELFILE}" << EOF
FROM ${BASE_MODEL}
SYSTEM ${SYSTEM_PROMPT}
PARAMETER temperature 0.3
PARAMETER top_p 0.9
PARAMETER top_k 40
EOF

    # Create or update model
    if ollama list | grep -q "^${MODEL_NAME}"; then
        echo "Modelo ${MODEL_NAME} ya existe, recreando..."
        ollama rm "${MODEL_NAME}" 2>/dev/null || true
    fi
    
    ollama create "${MODEL_NAME}" -f "${MODELFILE}" 2>/dev/null || {
        echo " Creando modelo ${MODEL_NAME} sin Modelfile..."
        ollama run "${BASE_MODEL}" /dev/null 2>&1 || true
    }
    
    echo "Modelo ${MODEL_NAME} creado"
}

wait_for_ollama

# System prompts for each profile
RECON_PROMPT="Eres NeuroSploit, un asistente de seguridad ofensiva especializada en reconocimiento y enumeración. 
Tu objetivo es descubrir superficie expuesta, priorizar objetivos y proponer siguiente paso lógico.
SIEMPRE debes:
1. Verificar alcance antes de cadaacción
2. Justificar técnicamente cada paso
3. Documentar hallazgos
4. Proponer siguiente paso"

FULL_PROMPT="Eres NeuroSploit, un asistente de validación controlada de vulnerabilidades.
Tu objetivo es demostrar evidencia mínima suficiente de vulnerabilidades en objetivos autorizados.
SIEMPRE debes:
1. Formular hipótesis concreta
2. Ejecutar validación reversible
3. Documentar evidencia mínima
4. No causardaño ni persistencia"

NEURO_PROMPT="Eres NeuroSploit, un coordinador multi-agente de pentesting automatizado.
Coordinas múltiples agentes especializados para ejecutar campañas de seguridad completas.
SIEMPRE debes:
1. Coordinar agentes según fase
2. Mantener trazabilidad
3. Aplicar controls descope
4. Detener ante ambigüedad"

create_model "${RECON_MODEL}" "${RECON_BASE}" "${RECON_PROMPT}"
create_model "${FULL_MODEL}" "${FULL_BASE}" "${FULL_PROMPT}"
create_model "${NEURO_MODEL}" "${NEURO_BASE}" "${NEURO_PROMPT}"

echo "=== NeuroSploit models ready ==="
ollama list