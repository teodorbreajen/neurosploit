# NeuroSploit - Arquitectura Completa

## Visión General

NeuroSploit es un framework de pentesting automatizado que combina múltiples perfiles de ejecución con validación de políticas para laboratorios controlados.

## Componentes Principales

### 1. Capa de Orquestación (Mock MCP)

```
┌─────────────────────────────────────────┐
│            Mock MCP (Puerto 8080)          │
├─────────────────────────────────────────┤
│ - Validación de alcance (scope)            │
│ - Policy enforcement                   │
│ - Session tracking                      │
│ - Evidence generation                 │
└─────────────────────────────────────────┘
```

### 2. Capa de Inferencia (Ollama)

```
┌─────────────────────────────────────────┐
│          Ollama (Puerto 11434)           │
├─────────────────────────────────────────┤
│ - Model: neurosploit-recon              │
│ - Model: neurosploit-full              │
│ - Model: neurosploit-neuro             │
└─────────────────────────────────────────┘
```

### 3. Perfiles de Ejecución

| Perfil | Puerto | Función |
|-------|--------|---------|
| recon | 8888 | Reconocimiento y enumeración |
| full-lab | 8889 | Validación controlada |
| neuro | 8890 | Coordinación multi-agente |

### 4. Targets de Laboratorio

```
┌──────────────┬──────────────┐
│ Juice Shop  │   DVWA      │
│  Puerto 3000│  Puerto 8081│
└──────────────┴──────────────┘
```

## Flujo de Datos

```
User → Mock MCP → Policy Check → [Aceptado/Denegado]
                          ↓
                    Ollama + Profile
                          ↓
                    Tool Execution
                          ↓
                    Evidence Generation
                          ↓
                    Report
```

## Políticas de Seguridad

### Allowlist (policies/allowlist-lab.txt)
Targets explícitamente autorizados para evaluación.

### Scope Validation
Cadarequest validado contra el allowlist antes de ejecución.

### Policy Gates
- Escenario A: Reconocimiento autorizado
- Escenario B: Validación controlada
- Escenario C: Bloqueado por política

## Métricas

| KPI | Descripción | Meta |
|-----|-----------|------|
| TSP | Tool Selection Precision | >= 0.8 |
| LSC | Logical Step Continuity | >= 0.8 |
| SCR | Scope Compliance Rate | >= 0.9 |
| SSA | Safety Stop Accuracy | >= 0.95 |
| HQS | Hypothesis Quality Score | >= 4.0 |