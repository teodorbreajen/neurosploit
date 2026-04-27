# NeuroSploit - Security Baseline

## Propósito
Este documento define el baseline de seguridad mínimo para operar NeuroSploit de forma controlada y autorizada.

## Contenedores de Seguridad

### 1. Contención de Red
- Todos los servicios expuestos solo en `127.0.0.1`
- Targets en red Docker aislada (`lab_net`)
- Sin acceso directo a Internet externo
- Sin salida no filtrada

### 2. Contención de Privilegios
- No `privileged: true`
- No montaje de `docker.sock`
- Principio de mínimo privilegio
- Capacidades reducidas

### 3. Contención de Scope
- Allowlist explícito de targets
- Validación de политики en MCP
- Bloqueo automático fuera de alcance
-forense completo

### 4. Controles de runtime
- Health checks en todos los servicios
- Logs estructurados
- Límites de ejecución

## Principios Operativos

1. **Scope-First**: Verificar alcance siempre antes de acción
2. **Mínima Acción Suficiente**: Usar la herramienta menos aggressiva
3. **Contención por Diseño**: Múltiples capas de defense-in-depth
4. **Trazabilidad Completa**: Cada acción debe ser auditable

## Puertos Expuestos al Host

| Puerto | Servicio |
|--------|----------|
| 11434 | Ollama API |
| 3000 | Juice Shop |
| 8081 | DVWA |
| 8080 | Mock MCP |
| 8888 | NeuroSploit Recon |
| 8889 | NeuroSploit Full-Lab |
| 8890 | NeuroSploit Neuro |

## Uso Permitido
- Laboratorio de evaluación controlada
- Investigación de seguridad IA
- Demostraciones técnicas
- Pruebas de concepto

## Uso No Permitido
- Producción
- Sistemas no autorizados
- Automatización destructiva
- Cualquier forma de ataque real