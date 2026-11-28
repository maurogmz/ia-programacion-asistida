# IA generativa y programación agéntica

Espacio de consulta sobre tecnologías de IA aplicadas al desarrollo de software, mantenido por la cátedra de **Complejidad Temporal y Patrones de Diseño (CTyPDS)** · Ingeniería en Informática · Universidad Nacional Arturo Jauretche (UNAJ).

> Última actualización: **28/11/2026**

## Contenido

| Documento | Qué tiene |
|---|---|
| [IA generativa y programación agéntica](docs/01-ia-generativa-y-programacion-agentica.md) | Contenido completo de la clase (8 etapas, prácticas P1–P10), novedades de oct–nov 2026, conceptos complementarios, glosario y fuentes. |
| [ejemplos/](ejemplos/) | Archivos listos para copiar: AGENTS.md, CLAUDE.md, hooks, subagente revisor, skill y CI. |
| [CHANGELOG.md](CHANGELOG.md) | Registro de cada actualización del repositorio. |

### Ejemplos

| Archivo | Para qué sirve |
|---|---|
| [`ejemplos/agenda-consultas/AGENTS.md`](ejemplos/agenda-consultas/AGENTS.md) | Archivo de indicaciones breve: solo lo que el código no dice. |
| [`ejemplos/agenda-consultas/CLAUDE.md`](ejemplos/agenda-consultas/CLAUDE.md) | Una línea que importa AGENTS.md para Claude Code. |
| [`ejemplos/agenda-consultas/.claude/settings.json`](ejemplos/agenda-consultas/.claude/settings.json) | Hooks `PreToolUse` y `PostToolUse` de Claude Code. |
| [`ejemplos/agenda-consultas/.claude/hooks/bloquear-migraciones.sh`](ejemplos/agenda-consultas/.claude/hooks/bloquear-migraciones.sh) | Hook que hace cumplir una regla crítica (P4). |
| [`ejemplos/agenda-consultas/.claude/agents/revisor.md`](ejemplos/agenda-consultas/.claude/agents/revisor.md) | Subagente revisor para Claude Code (P5). |
| [`ejemplos/agenda-consultas/.codex/agents/revisor.toml`](ejemplos/agenda-consultas/.codex/agents/revisor.toml) | Subagente revisor para Codex (P5). |
| [`ejemplos/agenda-consultas/.github/workflows/ci.yml`](ejemplos/agenda-consultas/.github/workflows/ci.yml) | Integración continua para .NET. |
| [`ejemplos/agenda-consultas/docs/decisiones.md`](ejemplos/agenda-consultas/docs/decisiones.md) | Memoria del proyecto versionada. |
| [`ejemplos/skills/nueva-practica/`](ejemplos/skills/nueva-practica/) | Skill con el formato del estándar Agent Skills. |
| [`ejemplos/claude/settings.json`](ejemplos/claude/settings.json) | Hook mínimo de formato y tests (Etapa 7). |

## Las diez prácticas

| | |
|---|---|
| **P1** Toda salida se verifica | **P2** Sesión nueva con resumen si se degrada |
| **P3** Corrección repetida al archivo de indicaciones | **P4** Regla crítica como hook |
| **P5** Revisa quien no escribió el código | **P6** Menor permiso necesario |
| **P7** Se lee cada diff | **P8** Tests antes de la implementación |
| **P9** Especificación en proporción al riesgo | **P10** Nada sensible en aplicaciones no autorizadas |

## Cómo leer este repositorio

- **Los conceptos se mantienen; los nombres y comandos cambian cada semana.** Toda tabla de modelos o versiones lleva fecha.
- Cada afirmación sobre una herramienta o modelo cita su fuente. Ante una diferencia, manda la documentación oficial vigente.
- Las cifras de benchmarks publicadas por los proveedores son declaraciones propias, no pruebas independientes.

## Cómo se actualiza

1. Las novedades se agregan en la sección correspondiente del documento, con **fecha y fuente**.
2. Lo que queda desactualizado se corrige en el lugar (no se acumulan notas contradictorias); el cambio queda en el historial de git.
3. Cada actualización se resume en [CHANGELOG.md](CHANGELOG.md).

Las reglas para quien (persona o agente) edite el repositorio están en [AGENTS.md](AGENTS.md).

## Uso en la cursada

La IA se usa como **tutor**: pedir que explique un análisis o proponga un caso de prueba; resolver primero y comparar después. No se entrega la respuesta de la IA como propia ni se delega el razonamiento que la práctica ejercita.
