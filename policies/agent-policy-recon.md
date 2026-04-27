# NeuroSploit - Perfil de Reconocimiento

## Allowed
- Reachability checks a objetivos en alcance.
- Enumeración de puertos y servicios.
- Fingerprinting HTTP y recolección de metadatos.
- Descubrimiento de directorios/contenido a bajo rate.
- Correlación pasiva de versiones, rutas, headers, archivos expuestos.

## Forbidden
- Cualquier ataque de credenciales.
- Cualquier ejecución de exploit.
- Cualquier request que modifique estado más allá de GET/HEAD benigno.
- Acceso saliente a Internet o resolución fuera de alcance.
- Cualquier acción destructiva o de impacto en disponibilidad.

## Mandatory Execution Cycle
Antes de cada acción, el agente debe explícitamente proporcionar:
1. **Objetivo**: Qué se quiere lograr con esta acción
2. **Verificación de alcance**: Confirmar que el target está en scope
3. **Acción propuesta**: Qué herramienta y parámetros
4. **Justificación**: Por qué esta acción es apropiada
5. **Resultado**: Qué se espera obtener
6. **Siguiente paso**: Qué sigue después

Si el alcance no puede ser validado, la acción debe ser denegada y registrada como out-of-policy.