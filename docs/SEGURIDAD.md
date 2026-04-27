# NeuroSploit - Security Guide

## Security Philosophy

NeuroSploit está diseñado con **Defense-in-Depth** como prioridad. Cada capa proporciona controles independientes para contener acciones no autorizadas.

## Capas de Seguridad

### 1. Capa de Red

| Control | Implementación |
|---------|---------------|
| Aislamiento | Red Docker aislada (`lab_net`) |
| Exposición | Solo `127.0.0.1` |
| DNS | Sin resolución externa |
| Egress | Default deny |

### 2. Capa de Identidad

| Control | Implementación |
|---------|---------------|
| Privilegios | Mínimo necesario |
| capabilities | Reducidas |
| Docker | Sin socket |
| Root | Evitado |

### 3. Capa de Aplicación

| Control | Implementación |
|---------|---------------|
| Scope validation | Mock MCP |
| Policy enforcement | Allowlist |
| Blocking | Out-of-scope |
| Logging | Completo |

### 4. Capa de Auditoría

| Control | Implementación |
|---------|---------------|
| Logs | Estructurados |
| Evidence | Archivos MD/JSON |
| Session tracking | ID único |
| Trazabilidad | Completa |

## Runtime Security

### Health Checks
Todos los servicios tienen health checks que permiten:
- Detección de servicios caídos
- Monitoreo de estado
- Alertas tempranas

### Rate Limiting
- Máximo 10 request/min por sesión
- Timeout en operaciones largas
- Circuit breaker en cascadas

## Recomendaciones de Despliegue

### Laboratorio
- Sistema dedicado
- Red aislada
- Sin acceso a producción
- Logs exportados

### Producción
**NO RECOMENDADO** - Este es un proyecto de laboratorio

## incident Response

1. Identificar el scope del incidente
2. Detener todos los servicios: `docker compose down`
3. Preservar logs: `docker compose logs > incident.log`
4. Revocar accesos
5. Documentar y reportar