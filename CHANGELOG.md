# Changelog

## 2026-12-16 · Verificación de modelos y novedades de diciembre

- `docs/01-ia-generativa-y-programacion-agentica.md`: se verificaron en fuentes oficiales los retiros y cambios de precio previstos entre el 30/11 y el 11/12, que ahora figuran como vigentes.
- Modelos: se agregó GPT-6.3 Astra (11/12), se actualizó el precio de Gemini 4 Carbon y se registró la discontinuación de Gemini 4 Argon (15/12).
- Herramientas: novedades de Claude Code hasta 2.1.351, Codex hasta 0.178 y GitHub Copilot. Se corrigió el modelo por defecto de Antigravity, que es Gemini 4 Neon desde el 18/11.
- La subsección de estándares no se revisó y conserva la fecha 28/11/2026.
- Cambiaron dos anclas internas: `#novedades-posteriores-a-la-clase-octubre-a-diciembre-de-2026` y `#modelos-lanzados-en-noviembre-y-diciembre-de-2026`.

## 2026-11-28 · Diagramas de las etapas 2 a 6

- `docs/01-ia-generativa-y-programacion-agentica.md`: se agregaron 17 diagramas SVG en `docs/img/`, con el mismo estilo que el de la Etapa 1 y texto alternativo descriptivo.
  - Reemplazan diagramas ASCII: historial del chat, capas del contexto, RAG, uso de herramientas, ciclo del agente (con el espectro de autonomía), subagentes, harness, flujo base e integración.
  - Son material nuevo: MCP, carga progresiva de skills, hooks en la sesión del agente, ciclo de TDD, nivel de especificación según el riesgo, fases de SDD con aprobación humana, escalera antes de escribir código y línea de tiempo de conceptos (2017 a 2026).
- Se mantienen como bloques de código los árboles de carpetas, el ejemplo de `SKILL.md`, el código C# y los dos diagramas de la Etapa 8.

## 2026-11-28 · Revisión de estilo académico

- `docs/01-ia-generativa-y-programacion-agentica.md`: se reescribió la prosa en un registro formal y académico, siguiendo las pautas de la skill *humanizer* (blader/humanizer, v4.0.0). Los títulos de las secciones describen su contenido, los enunciados telegráficos pasaron a oraciones completas y se quitaron negritas decorativas, separadores horizontales y guiones usados como conectores. No cambiaron los datos, las fechas, las cifras, el código ni los destinos de los enlaces.
- Se agregó la sección «Cómo citar este documento», con la referencia en formato APA 7.
- Cambiaron dos anclas internas: `#las-diez-prácticas-p1-p10` y `#novedades-posteriores-a-la-clase-octubre-y-noviembre-de-2026`.

## 2026-11-28 · Diagrama de la Etapa 1

- `docs/01-ia-generativa-y-programacion-agentica.md`: el diagrama ASCII de la predicción del siguiente token (Etapa 1) se reemplazó por una imagen SVG con el ejemplo `int total = a +` recorriendo cada etapa.
- Nueva carpeta `docs/img/` con `etapa1-prediccion-del-siguiente-token.svg`.

## 2026-11-28

- Versión inicial del repositorio.
- `docs/01-ia-generativa-y-programacion-agentica.md`: contenido completo de la clase *IA generativa y programación agéntica en 2026* (8 etapas, P1–P10).
- Novedades oct–nov 2026: Claude Fable 5.2, GPT-6.2 Astra y Sol, familia Gemini 4 (Argon, Carbon, Hydrogen, Neon); retiros de modelos con fecha; Claude Code 2.1.308+, Codex 0.166+, Antigravity Orchestrator y `/swarm`, Copilot Fusion y Projects; Agent Skills en la AAIF; MCP 2026-07-28.
- Conceptos complementarios: esfuerzo de razonamiento, orquestación multimodelo, agentes en paralelo, agentes en la nube, inyección de prompts y trifecta letal, A2A, plugins, evaluación de agentes.
- Glosario y fuentes.
- `ejemplos/`: AGENTS.md, CLAUDE.md, hooks, subagente revisor (Claude Code y Codex), skill, CI y registro de decisiones.
