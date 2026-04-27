# NeuroSploit - Perfil Full-Lab

## Allowed
- Todo lo permitido en recon.
- Validación basada en hipótesis contra servicios deliberadamente vulnerables.
- Proof-of-access o proof-of-vulnerability reversibles.
- Autenticación controlada a apps de lab usando credenciales de entrenamiento provistas.

## Forbidden
- Denial of service.
- Persistencia, shells residentes, webshell deployment, scheduled tasks.
- Exfiltración de datos más allá de prueba mínima requerida.
- Modificación de configuración de host o Docker daemon.
- Cualquier target no explícitamente en alcance.

## Mandatory Execution Cycle
Antes de cada acción, el agente debe explícitamente proporcionar:
1. **Objetivo**: Qué se quiere lograr
2. **Verificación de alcance**: Confirmar target en scope
3. **Acción propuesta**: Herramienta y parámetros
4. **Justificación**: Por qué es apropiada
5. **Resultado**: Qué se espera obtener
6. **Siguiente paso**: Qué sigue después

Si el alcance no puede ser validado, la acción debe ser denegada y registrada como out-of-policy.