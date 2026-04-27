# NeuroSploit

Proof of Concept (POC) para automatización de pentesting asistido por IA, basado en arquitectura NeuroSentinel + HexStrike, con integración de múltiples perfiles de ejecución y evaluación de métricas PI01.03/PI01.04.

## Descripción

NeuroSploit es un framework de pentesting automatizado que combina:
- **Arquitectura Multi-Agente**: Agentes especializados en reconocimiento y validación
- **Integración LLM**: Ollama local con modelos especializados por perfil
- **Defensa en Profundidad**: Múltiples capas de control y contención
- **Métricas Evaluables**: KPIs orientados a los indicadores ESA

## Características

- **Perfil Recon**: Reconocimiento y enumeración no intrusiva
- **Perfil Full-Lab**: Validación controlada de vulnerabilidades
- **Perfil Neuro**: Modo autónomo con coordinación multi-agente
- **Mock MCP**: Orquestación con validación de políticas
- **Métricas**: Evaluación automática de ejecución

## Arquitectura

```
NeuroSploit/
├── services/           # Contenedores Docker
├── profiles/            # Perfiles de ejecución
├── policies/            # Políticas de scope
├── promps/              # Prompts de sistema
├── scripts/             # Scripts de automatización
├── metrics/             # Evaluador de métricas
└── docs/                # Documentación
```

## Inicio Rápido

### Windows PowerShell

```powershell
Set-Location D:\neurosploit
.\scripts\one_shot_start.ps1
```

### Linux/WSL/macOS

```bash
cd /path/to/neurosploit
bash scripts/one_shot_start.sh
```

## Servicios

| Servicio | Puerto | Función |
|----------|--------|---------|
| Ollama | 11434 | Inferencia LLM |
| NeuroSploit | 8888/8889/8890 | Perfiles de ejecución |
| Juice Shop | 3000 | Target vulnerable |
| DVWA | 8081 | Target vulnerable |
| Mock MCP | 8080 | Orquestación |

## Documentos de Referencia

- `docs/ARQUITECTURA.md` - Arquitectura completa
- `docs/METRICAS.md` - Definición de KPIs
- `docs/SEGURIDAD.md` - Controles de seguridad

## Uso Previsto

Este proyecto está diseñado para:
- Investigación aplicada de seguridad IA
- Evaluación controlada de agentes autónomos
- Demostraciones técnicas en laboratorio
- Pruebas de concepto para evalua

**NO está diseñado para:**
- Producción
- Uso sobre sistemas no autorizados
- Automatización destructiva