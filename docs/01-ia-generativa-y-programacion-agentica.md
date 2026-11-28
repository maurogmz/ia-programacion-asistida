# IA generativa y programación agéntica (2026)

> Material de consulta de **Complejidad Temporal y Patrones de Diseño (CTyPDS)** · Ingeniería en Informática · UNAJ
> Autor: Ing. Mauro Gómez · Basado en la presentación *IA generativa y programación agéntica en 2026* (2.º cuatrimestre de 2026), ampliada con novedades hasta el **28/11/2026**.

Este documento recorre el mismo camino que la clase: **qué es y cómo funciona** un modelo (etapas 1–3), **cómo se usa con criterio** (etapas 4–5) y **síntesis y aplicación** (etapas 6–8). Al final se agregan las novedades posteriores a la clase y conceptos nuevos que conviene conocer.

**Regla de lectura:** los *conceptos* se mantienen; los *nombres de modelos, versiones y comandos* cambian cada semana. Toda tabla con fechas vale para la fecha indicada.

---

## Índice

1. [Cómo funciona un modelo de lenguaje](#etapa-1--cómo-funciona-un-modelo-de-lenguaje)
2. [Cómo se le comunica una tarea al modelo](#etapa-2--cómo-se-le-comunica-una-tarea-al-modelo)
3. [Del chat a la ejecución de tareas](#etapa-3--del-chat-a-la-ejecución-de-tareas)
4. [Cómo se organiza el trabajo](#etapa-4--cómo-se-organiza-el-trabajo)
5. [Calidad y responsabilidad](#etapa-5--calidad-y-responsabilidad)
6. [Cuándo apareció cada concepto](#etapa-6--cuándo-apareció-cada-concepto)
7. [Dos herramientas, una misma tarea](#etapa-7--dos-herramientas-una-misma-tarea)
8. [Caso integrador: agenda de consultas](#etapa-8--caso-integrador-agenda-de-consultas-de-la-cátedra)
9. [Las diez prácticas (P1–P10)](#las-diez-prácticas-p1p10)
10. [Novedades posteriores a la clase (oct–nov 2026)](#novedades-posteriores-a-la-clase-octubrenoviembre-2026)
11. [Conceptos complementarios](#conceptos-complementarios)
12. [Glosario](#glosario)
13. [Fuentes](#fuentes)

---

## Etapa 1 · Cómo funciona un modelo de lenguaje

**Se definen:** token · modelo de lenguaje · ventana de contexto · alucinación

### Un LLM genera texto prediciendo el siguiente token

Un **modelo de lenguaje** (LLM, *Large Language Model*) no "busca" respuestas: **predice el próximo token** a partir de todos los anteriores y repite el proceso hasta completar la respuesta.

![Diagrama en cinco etapas: Entrada (texto escrito hasta ahora) → Tokens (el texto se parte en unidades) → Transformer (pondera cada token según los anteriores) → Probabilidades (una por cada token candidato) → Token elegido (se agrega al final del texto). Una flecha de regreso indica que el proceso se repite con el texto ampliado hasta completar la respuesta. Ejemplo: con «int total = a +» el modelo asigna probabilidades a b, 1, c… y elige b.](img/etapa1-prediccion-del-siguiente-token.svg)

Ejemplo: con el texto `int total = a + ▮`, el modelo asigna probabilidades a candidatos como `b`, `1`, `c`… y elige uno (en el diagrama, los porcentajes son ilustrativos).

- **Token:** unidad en la que se parte el texto (una palabra, parte de una palabra o un símbolo).
- **Transformer:** arquitectura de red neuronal que pondera cada token según los anteriores (mecanismo de *atención*; Vaswani et al., 2017).

### Lo que no está en la ventana de contexto no existe para el modelo

| Concepto | Qué es | Consecuencia práctica |
|---|---|---|
| **Ventana de contexto** | Todo lo que el modelo recibe en una interacción, medido en tokens. Capacidad limitada. | La información posterior al entrenamiento, o propia del proyecto, **solo llega al modelo si entra por el contexto**. |
| **Temperatura** | Grado de azar al elegir el próximo token. | Explica por qué un mismo pedido da respuestas distintas. |
| **Fecha de corte** | Último momento cubierto por el entrenamiento. | Lo aprendido queda fijo; lo nuevo hay que aportarlo. |

> **Actualización (nov 2026):** varios modelos de razonamiento recientes **no aceptan** ajustar `temperature`, `top_p` o `top_k` (p. ej., Claude Fable 5.2 razona siempre y se recomienda omitirlos). La aleatoriedad sigue existiendo, pero la controla el proveedor. Ver [Esfuerzo de razonamiento](#1-esfuerzo-de-razonamiento).

### Una alucinación es una respuesta falsa con apariencia correcta

```csharp
// Sugerencia del modelo
var lista = new List<int> { 3, 1, 2 };
lista.SortDescendingFast();   // ❌ no existe en .NET: no compila
Console.WriteLine(lista[0]);
```

Se detecta **verificando**:

1. **Compilar:** el error aparece antes de ejecutar.
2. **Ejecutar los tests:** comprueban el comportamiento pedido.
3. **Consultar la documentación oficial** ante cualquier API dudosa.

> **P1 · Toda salida se verifica.**

### Familias de modelos por costo y capacidad

Cada proveedor ofrece una familia: un modelo de **mayor capacidad**, uno de **uso general** y uno de **bajo costo y alto volumen**. **El modelo se elige por tarea**; los criterios se mantienen aunque la tabla cambie en semanas.

**Tabla de la clase (octubre de 2026):**

| Proveedor | Mayor capacidad | Uso general | Bajo costo y alto volumen |
|---|---|---|---|
| Anthropic | Claude Opus 5.5 (22/09) | Claude Sonnet 5.5 (28/09) | Claude Haiku 5.5 (07/10) |
| OpenAI | GPT-6 Astra | GPT-6.1 Sol (por defecto en Codex CLI, 07/10) | GPT-6 Luna (22/09) |
| Google | Gemini 3.1 Pro (vista previa) | Gemini 3.8 Flash (02/09) | Gemini 3.5 Flash-Lite (21/07) |

**Tabla actualizada (28/11/2026):** ver [Modelos lanzados en noviembre de 2026](#modelos-lanzados-en-noviembre-de-2026).

---

## Etapa 2 · Cómo se le comunica una tarea al modelo

**Se definen:** chat · prompt · indicaciones · ingeniería de contexto · RAG

### Un chat reenvía todo el historial en cada turno

El modelo **no recuerda** entre turnos: la aplicación reenvía el historial completo junto con el nuevo pedido.

```
Turno 1: [prompt₁]
Turno 2: [prompt₁, respuesta₁, prompt₂]
Turno 3: [prompt₁, respuesta₁, prompt₂, respuesta₂, prompt₃]   ← la ventana se llena
```

- **Prompt:** el pedido de cada turno.
- Cuanto más largo el historial, más ruido y más costo; la calidad puede **degradarse**.

> **P2 · Si la conversación se degrada, se abre una sesión nueva con un resumen de lo decidido.**

### Un buen prompt indica objetivo, contexto, restricciones y criterio de éxito

| Pedido vago | Pedido claro |
|---|---|
| `Resolver el ejercicio 4.` | **Objetivo:** implementar `OrdenPorDuracion` como Strategy en C#.<br>**Contexto:** `Playlist.cs` y `Cancion.cs`.<br>**Restricciones:** sin LINQ; no modificar `Cancion`.<br>**Éxito:** pasan los tests de `PlaylistTests`.<br>**Formato:** plan y complejidad antes del código. |
| El modelo debe adivinar lenguaje, restricciones y forma de verificación. | Nada queda librado a la suposición. |

Plantilla: **Objetivo · Contexto · Restricciones · Criterio de éxito · Formato.**

### El modelo responde a todo su contexto, organizado en capas

```
┌───────────────────────────────┐
│ Indicaciones del sistema      │ ← las define la aplicación
│ Indicaciones del proyecto     │ ← las define el equipo (AGENTS.md, CLAUDE.md)
│ Documentos aportados          │ ← archivos, fragmentos, resultados de herramientas
│ Historial                     │ ← turnos anteriores
│ Pedido actual                 │ ← el prompt de este turno
└───────────────────────────────┘
   Todas las capas compiten por el mismo espacio.
```

**Ingeniería de contexto:** decidir qué entra al contexto y qué queda afuera. **Más ruido produce peores respuestas.** (El término se popularizó en junio de 2025 como evolución de "ingeniería de prompts".)

### RAG: el modelo consulta un corpus propio antes de responder

**RAG** (*Retrieval-Augmented Generation*, generación aumentada por recuperación):

```
Indexación (una vez)
  Corpus → Fragmentos → Embeddings → Índice
  (documentos propios) (partes acotadas) (vectores de significado) (búsqueda por similitud)

Consulta (cada vez)
  Pregunta → Búsqueda → Contexto → Respuesta
  (del usuario) (fragmentos parecidos) (pregunta + fragmentos) (con cita a la fuente)
```

- **Corpus:** conjunto de documentos propios.
- **Embedding:** vector numérico que representa el significado de un fragmento; textos parecidos quedan cerca.

### Modos de estudio y cuadernos con fuentes propias

| Aplicación | Qué hace | Para qué conviene en la cursada |
|---|---|---|
| ChatGPT Study Mode | Guía con preguntas en lugar de dar la respuesta | Entender un tema nuevo paso a paso |
| Claude Learning Mode | Insiste en el razonamiento propio del estudiante | Practicar la justificación de una solución |
| Gemini Guided Learning | Explicaciones guiadas con preguntas de control | Repasar conceptos antes de una práctica |
| NotebookLM | Responde solo con las fuentes cargadas (RAG) | Estudiar con las teóricas y prácticas de la materia |

---

## Etapa 3 · Del chat a la ejecución de tareas

**Se definen:** uso de herramientas · agente · archivos de indicaciones · MCP · skills · hooks · subagentes · harness

### Uso de herramientas (*tool use* / *function calling*)

El modelo **no ejecuta nada**: **solicita** acciones que un programa ejecuta.

```
1. Modelo   → solicita: ejecutar `dotnet test`
2. Programa → ejecuta el comando
3. Programa → devuelve: "2 tests fallan"
4. Modelo   → responde con datos reales
```

- **Herramienta:** función que el programa ofrece al modelo, con nombre y parámetros.
- Los productos como Claude Code o Codex se llaman **herramientas de programación** (*coding agents*).

### Un agente repite planificar, actuar y observar

```
        Planificar
         ↗     ↘
   Observar ← Actuar        (bucle hasta cumplir el objetivo)
```

- **Agente:** modelo que trabaja **en bucle con herramientas** hasta cumplir un objetivo.
- **Programación agéntica:** delegar tareas completas a un agente, **con supervisión humana**.

Espectro de autonomía: **Autocompletado → Chat → Asistente en el editor → Agente.** Más autonomía implica **más supervisión necesaria**.

### Archivos de indicaciones: AGENTS.md y CLAUDE.md

```
mi-proyecto/
├── AGENTS.md     ← convenciones generales (formato abierto)
├── CLAUDE.md     ← equivalente específico de Claude Code
├── README.md
├── src/
└── tests/
```

- **AGENTS.md:** formato abierto publicado en agosto de 2025; desde el 09/12/2025 lo administra la **Agentic AI Foundation (AAIF)** de la Linux Foundation. Lo leen Codex, Cursor, Gemini CLI, GitHub Copilot y más de 30 herramientas.
- **CLAUDE.md:** equivalente de Claude Code. Desde la versión **2.1.277 (18/09/2026)**, Claude Code **lee AGENTS.md si no hay CLAUDE.md** (configurable en `/config` → *Project instructions*).
- Para que ambas herramientas lean las mismas reglas: `CLAUDE.md` con una sola línea `@AGENTS.md`.

> **P3 · Una corrección que se repite pasa al archivo de indicaciones.**

### Un archivo de indicaciones conviene breve y escrito por el equipo

Estudio de Gloaguen et al. (ETH Zürich / LogicStar, *Evaluating AGENTS.md*, arXiv 2602.11988v2): tasa de resolución promedio de cuatro agentes.

| Condición | Tasa de resolución |
|---|---|
| Sin archivo de indicaciones | 59,6 % |
| Archivo generado por un LLM | 57,8 % |
| Archivo escrito por el equipo | 61,9 % |

Además, un archivo generado por LLM aumentó **≈ 20 % el costo de procesamiento**.

**Matiz de P3:** al archivo pasan **las reglas que el código no expresa**, no un resumen del repositorio. Un archivo generado automáticamente (`/init`) **se revisa y se recorta**.

### MCP: protocolo abierto para conectar agentes con herramientas y datos

**MCP** (*Model Context Protocol*): el agente actúa como **cliente MCP** y se conecta a **servidores MCP** (repositorio, base de datos, tareas, navegador, documentación, archivos…).

| Qué ofrece | Qué riesgo agrega |
|---|---|
| Una integración por servicio, válida para cualquier agente compatible. | Cada servidor **amplía lo que el agente puede leer y hacer**. |
| Especificación vigente **2026-07-28**: núcleo **sin estado**, cada solicitud lleva todo su contexto. | Se instalan **solo servidores de origen conocido**. |

Publicado por Anthropic el 25/11/2024; donado a la AAIF en diciembre de 2025.

### Skills: procedimientos que el agente carga solo cuando los necesita

```
nueva-practica/
├── SKILL.md        ← name + description (frontmatter) + instrucciones
└── plantilla.md    ← recursos adicionales
```

```markdown
---
name: nueva-practica
description: Arma el enunciado de una práctica con el formato de la cátedra.
---
1. Leer plantilla.md
2. ...
```

**Carga progresiva:** siempre está en contexto solo el **nombre y la descripción** (pocas líneas); el contenido completo se carga **cuando la tarea lo requiere**.

| Herramienta | Ubicación en el proyecto |
|---|---|
| Claude Code | `.claude/skills/<nombre>/SKILL.md` |
| Codex | `.agents/skills/<nombre>/SKILL.md` |

Anthropic presentó Agent Skills el 16/10/2025, lo publicó como estándar abierto el 18/12/2025 y lo **donó a la AAIF el 22/10/2026**.

### Hooks: scripts que se ejecutan en cada evento

Un **hook** ejecuta un script en un evento del ciclo del agente **sin depender de que el modelo lo recuerde**.

| Evento | Momento | Uso típico |
|---|---|---|
| `SessionStart` | Inicio de sesión | Cargar el contexto del proyecto |
| `PreToolUse` | Antes de usar una herramienta | Bloquear `rm -rf` o archivos protegidos |
| `PostToolUse` | Después de editar | Formatear y ejecutar el linter |
| `Stop` | Al terminar la tarea | Ejecutar los tests y avisar |

> **P4 · Una regla crítica se implementa como hook, no como indicación.** Una indicación puede no cumplirse; un hook se ejecuta en cada evento.

Ejemplos: [`ejemplos/claude/settings.json`](../ejemplos/claude/settings.json).

### Subagentes: contexto propio y resultado acotado

```
            Orquestador
     (divide, delega e integra)
   ┌──────┬────────┬─────────┬──────┐
Investigador Implementador Verificador Revisor
```

| Conviene cuando | No conviene cuando |
|---|---|
| Hay que leer mucho para extraer poco. | La tarea es chica o muy acoplada: **cada subagente empieza de cero**. |
| Las tareas son independientes. | |
| Se necesita **revisión sin sesgo de autor**. | |

> **P5 · El código lo revisa alguien que no lo escribió.**

### Memoria del proyecto

- **Sin memoria:** cada sesión hay que volver a explicar todo.
- **Archivos versionados** (p. ej. `docs/decisiones.md`): escritos y revisados por el equipo.
- **Memorias automáticas:** notas que toma cada herramienta. **Se revisan:** una memoria vieja induce errores.

La memoria versionada **se revisa en los pull requests como el código**.

### Permisos y sandbox

| Nivel | Uso | Claude Code | Codex |
|---|---|---|---|
| Solo lectura | Explorar y planificar | modo plan | `--sandbox read-only` |
| Edición del proyecto | Editar y ejecutar en el repo | `acceptEdits` | `--sandbox workspace-write` |
| Clasificador por acción | Un modelo revisa cada acción | modo automático | — |
| Sin restricciones | **Solo en un entorno aislado** | `bypass` | `--yolo` |

> **P6 · Se concede el menor permiso necesario.**

El modo automático es el inicial en Claude Code desde la 2.1.283. **No aplica P6 por sí solo:** para explorar conviene el modo plan, y tampoco reemplaza la lectura de cada cambio.

> **Actualización (nov 2026):** Claude Code 2.1.314 agregó `permissions.blockWritesOutsideWorkingDirectories`, que hace que las herramientas de escritura rechacen rutas fuera de los directorios de trabajo **en cualquier modo de permiso**.

### Agente = Modelo + Harness

```
┌─────────────── Harness del equipo ────────────────┐
│ AGENTS.md · skills · MCP · hooks                   │
│ subagentes · memoria · permisos                    │
│  ┌──────── Harness de la herramienta ─────────┐   │
│  │ bucle · indicaciones del sistema           │   │
│  │            ┌────────┐                      │   │
│  │            │ Modelo │                      │   │
│  │            └────────┘                      │   │
│  └────────────────────────────────────────────┘   │
└────────────────────────────────────────────────────┘
```

**Harness:** todo lo que rodea al modelo en un agente. Decide **qué ve, qué puede hacer y qué se verifica**. Con el mismo modelo, dos agentes rinden distinto según su harness.

### Herramientas de programación: mismos estándares, distinto lugar de trabajo

| Herramienta | Dónde trabaja | Lee AGENTS.md | Adopta Agent Skills |
|---|---|---|---|
| Claude Code | Terminal, IDE, escritorio y web | Sí, si no hay CLAUDE.md | Sí |
| Codex | CLI, IDE, escritorio y nube | Sí | Sí |
| Gemini CLI | Terminal | Sí | Sí |
| GitHub Copilot | Editor y GitHub | Sí | Sí |
| Cursor | Editor | Sí | Sí |

Otras herramientas activas en nov 2026: **Google Antigravity** (IDE "agent-first" de Google), OpenCode, Devin, Kiro, Grok Build.

---

## Etapa 4 · Cómo se organiza el trabajo

**Se definen:** flujo base · TDD · vibe coding · SDD · integración continua

### Flujo base

```
Explorar → Planificar → Implementar → Verificar → Confirmar
(leer y     (pedir un     (cambios      (tests,       (commit
 explicar    plan y        chicos)       ejecución     chico)
 sin modif.) revisarlo)                  y diff)
        ↑_____________ si falla o se desvía, se vuelve al plan
```

- **Diff:** diferencias entre la versión anterior y la nueva del código.

> **P7 · Se lee cada diff antes de confirmar.**

### TDD: los tests definen cuándo una tarea está terminada

| Fase | Qué pasa | Rol |
|---|---|---|
| **Rojo** | Un test que falla | La persona define el caso; el agente puede proponer otros. |
| **Verde** | Código mínimo que lo pasa | El agente implementa; la persona lee el diff. |
| **Refactor** | Mejorar sin romper | El agente propone; los tests confirman. |

> **P8 · Los tests se escriben antes de la implementación.**

### El nivel de especificación acompaña el costo de equivocarse

| | Vibe coding | Ingeniería asistida | SDD |
|---|---|---|---|
| Qué es | Se acepta el código **sin leerlo** en detalle. | Flujo base y TDD; se lee cada diff. | Especificación, plan y tareas **antes del código**. |
| Cuándo | Solo prototipos descartables, en rama aparte. Si se mantiene, vuelven P7 y P8. | Trabajo cotidiano, prácticas de la materia. | Riesgo alto: cambios grandes, duraderos o en equipo. |

→ más especificación, revisión y verificación a medida que sube el riesgo.

> **P9 · Se especifica en proporción al riesgo.**

### SDD (*Spec-Driven Development*)

| # | Fase | Documento | Contenido |
|---|---|---|---|
| 1 | Especificar | `spec.md` | Qué y por qué |
| 2 | Planificar | `plan.md` | Cómo |
| 3 | Dividir | `tasks.md` | Tareas verificables |
| 4 | Implementar | código | Una tarea por vez |
| 5 | Verificar | tests | Contra la especificación |

**Aprobación humana entre fases.** GitHub Spec Kit: publicado el 02/09/2025; versión 1.0.0 el 21/08/2026. En mayo de 2026 se propuso en su repositorio, a prueba, aplicar SDD **solo cuando el alcance o el riesgo lo justifican**.

### La automatización cubre lo verificable; el criterio queda en las personas

```
Commit → Hook local → Integración continua → Revisión de agente → Revisión humana → Integración
(persona   (formato     (build, tests,         (comentarios          (criterio y        (rama
 o agente)  y linter)    análisis)              en el cambio)         decisión)          principal)
└──────────────── Automático ────────────────┘                     └── Persona ──┘
```

| Se automatiza | Se revisa |
|---|---|
| Lo que se verifica con un comando: formato, compilación, tests, análisis estático. | Lo que requiere criterio: diseño, alcance, seguridad, decisión de integrar. |

### El flujo conveniente depende del objetivo

| Objetivo | Flujo |
|---|---|
| Programar una funcionalidad | Riesgo alto: SDD. Riesgo bajo: flujo base con TDD. |
| Depurar | Test que reproduce el error → hipótesis → corrección mínima. |
| Estudiar un tema | Modo de estudio o cuaderno con las fuentes de la materia. |
| Preparar un examen | Resolver **sin IA**; después comparar y pedir preguntas. |
| Revisar código | Subagente revisor y después revisión humana. |

---

## Etapa 5 · Calidad y responsabilidad

**Se definen:** deuda técnica · sobreingeniería

### La deuda técnica se controla desde cada diff

**Deuda técnica:** costo futuro de los atajos y de las decisiones que dificultan modificar el código. El costo principal está en **mantener**.

Un agente con contexto limitado **tiende a crear funciones nuevas en lugar de reutilizar las existentes**. Cómo se previene:

- Pedir que se busque y reutilice código existente.
- Revisar cada diff buscando duplicación.
- Reservar tareas explícitas de refactor.
- Medir con análisis estático en la integración continua.

### Escalera antes de escribir código nuevo

1. ¿Hace falta? (**YAGNI**)
2. ¿Ya existe en el proyecto?
3. ¿Lo resuelve la biblioteca estándar?
4. ¿Lo resuelve una dependencia instalada?
5. ¿Alcanza con una línea?
6. Recién entonces, el código mínimo.

- **Sobreingeniería:** complejidad que la tarea no requiere.
- Se detiene en el **primer escalón** que resuelve el requisito.
- **Nunca** se quitan validaciones, manejo de errores ni seguridad.
- **Un patrón se justifica por un problema concreto presente.**

### La responsabilidad sobre el código es de quien lo integra

| Área | Regla |
|---|---|
| Datos y secretos | Datos personales y código de terceros solo en aplicaciones autorizadas (en Argentina, Ley 25.326). |
| Permisos del agente | Menor permiso necesario y entornos aislados (P6). |
| Transparencia | Declarar el uso de IA en la cátedra, la empresa o el proyecto. |
| Autoría y calidad | El código generado se revisa y **se defiende como propio**. |

> **P10 · Ningún dato sensible entra en una aplicación no autorizada.** Las credenciales no entran en ningún prompt.

### En la cursada la IA se usa como tutor

| Uso recomendado | Uso a evitar |
|---|---|
| Pedir que explique un análisis o proponga un caso de prueba. | Entregar la respuesta de la IA como propia. |
| Resolver primero y comparar después. | Delegar el razonamiento que la práctica ejercita. |

---

## Etapa 6 · Cuándo apareció cada concepto

### Conceptos de base (2017–2024)

| Fecha | Concepto | Fuente |
|---|---|---|
| 12/06/2017 | Transformer | Vaswani et al., arXiv 1706.03762 |
| 22/05/2020 | RAG | Lewis et al., arXiv 2005.11401 |
| 28/05/2020 | LLM y prompts (GPT-3) | Brown et al., arXiv 2005.14165 |
| 06/10/2022 | Agentes (ReAct) | Yao et al., arXiv 2210.03629 |
| 30/11/2022 | Chat (ChatGPT) | OpenAI, *Introducing ChatGPT* |
| 13/06/2023 | Uso de herramientas | OpenAI, *Function calling* |
| 25/11/2024 | MCP | Anthropic, *Introducing MCP* |

### Un concepto nuevo cada pocos meses (2025–2026)

| Fecha | Concepto | Fuente |
|---|---|---|
| 02/02/2025 | Vibe coding | Karpathy en X |
| 24/02/2025 | CLAUDE.md (Claude Code) | Release notes de Claude Code |
| 16/06/2025 | Trifecta letal (seguridad de agentes) | Willison |
| 25/06/2025 | Ingeniería de contexto | Karpathy en X; Willison |
| 30/06/2025 | Hooks | Release notes de Claude Code |
| 24/07/2025 | Subagentes | Changelog Claude Code 1.0.60 |
| 20/08/2025 | AGENTS.md | agents.md; OpenAI |
| 02/09/2025 | SDD (Spec Kit) | GitHub Blog |
| 16/10/2025 | Skills | Anthropic, *Agent Skills* |
| 18/11/2025 | IDE "agent-first" (Antigravity) | Google |
| 09/12/2025 | AAIF | OpenAI; Linux Foundation |
| 02/2026 | Harness engineering | arXiv 2609.00006 |
| 28/07/2026 | MCP sin estado | Especificación 2026-07-28 |
| 18/09/2026 | Claude Code lee AGENTS.md | Changelog Claude Code 2.1.277 |
| 01/10/2026 | Mods: extensiones del harness | Changelog Claude Code 2.1.287 |
| 22/10/2026 | Agent Skills pasa a la AAIF | Anthropic; AAIF |
| 28/10/2026 | Enrutamiento de modelos por paso (Copilot Fusion) | GitHub Universe |
| 10–12/11/2026 | Orquestación multimodelo y equipos de agentes en paralelo (Antigravity Orchestrator, `/swarm`) | Google |

*Agregadas después de la clase: trifecta letal, Antigravity, Claude Code lee AGENTS.md, Agent Skills en la AAIF, Copilot Fusion y Antigravity Orchestrator.*

### Este campo se actualiza como un framework

Entre el 5 y el 16 de octubre de 2026 se publicaron las versiones 2.1.290 → 2.1.302 de Claude Code; entre el 22/10 y el 03/11, las 2.1.308 → 2.1.318 (582 entradas de changelog). Codex CLI publica en promedio una versión cada ~4 días.

**Cómo mantenerse al día:**

- Changelogs oficiales de cada herramienta.
- Especificaciones: MCP, AGENTS.md, Agent Skills.
- Fecha de cada fuente: se prioriza la versión vigente.
- **Conceptos antes que comandos:** son transferibles.

---

## Etapa 7 · Dos herramientas, una misma tarea

**Tarea:** en el repositorio de la Práctica 2, agregar a `Playlist` un orden por duración mediante **Strategy** (`OrdenPorDuracion`), con tests xUnit escritos primero.

**Requisitos:** repositorio git · SDK de .NET · rama nueva.

**Criterio de terminado:** tests en verde · diff leído (P7) · revisión sin sesgo de autor (P5) · commit chico.

### Con Claude Code

| Paso | Comando o acción | Qué produce | Cómo se verifica |
|---|---|---|---|
| 1 | `claude` → `/init` | Borrador de CLAUDE.md | Leerlo y recortar a reglas que el código no dice |
| 2 | `Shift+Tab` hasta modo plan (o `claude --permission-mode plan`) | Explicación del código actual, sin ediciones | Contrastar con `Playlist.cs` |
| 3 | «Plan para OrdenPorDuracion como Strategy, tests primero» | Plan con archivos y pasos | Aprobarlo o corregirlo antes de editar |
| 4 | «Escribir los tests xUnit sin implementar» | `PlaylistTests` con casos nuevos | `dotnet test`: en rojo |
| 5 | «Implementar lo mínimo para que pasen» | Clase `OrdenPorDuracion` y su uso en `Playlist` | `dotnet test` en verde y lectura del diff (P7) |
| 6 | Hook `PostToolUse` en `.claude/settings.json` | `dotnet format` y tests tras cada edición | Salida del hook en la sesión |
| 7 | `/code-review` o subagente revisor | Lista de hallazgos | La persona decide cada uno (P5) |
| 8 | `git commit -m "Orden por duración"` | Commit chico en la rama | `git log -1` |

### Con Codex

| Paso | Comando o acción | Qué produce | Cómo se verifica |
|---|---|---|---|
| 1 | `codex` → `/init` | Borrador de AGENTS.md | Leerlo y recortar a reglas que el código no dice |
| 2 | `codex --sandbox read-only` «Explicar cómo se ordena Playlist» | Explicación del código actual, sin ediciones | Contrastar con `Playlist.cs` |
| 3 | `/plan` «OrdenPorDuracion como Strategy, tests primero» | Plan con archivos y pasos | Aprobarlo o corregirlo antes de editar |
| 4 | «Escribir los tests xUnit sin implementar» | `PlaylistTests` con casos nuevos | `dotnet test`: en rojo |
| 5 | `codex -s workspace-write -a on-request` «Implementar lo mínimo» | Clase `OrdenPorDuracion` y su uso en `Playlist` | `dotnet test` en verde y lectura del diff (P7) |
| 6 | Hook `PostToolUse` en `.codex/hooks.json` | Formato y tests tras cada edición | Aprobar el hook con `/hooks`; ver su salida |
| 7 | `codex review --uncommitted` | Lista de hallazgos | La persona decide cada uno (P5) |
| 8 | `git commit -m "Orden por duración"` | Commit chico en la rama | `git log -1` |

### Equivalencias

| Concepto | Claude Code | Codex |
|---|---|---|
| Archivo de indicaciones | `CLAUDE.md` (o `AGENTS.md` si no hay) | `AGENTS.md` |
| Solo lectura y plan | modo plan (`Shift+Tab`) | `--sandbox read-only` · `/plan` |
| Skills | `.claude/skills/` | `.agents/skills/` |
| Hooks | `.claude/settings.json` | `.codex/hooks.json` |
| Subagentes | `.claude/agents/*.md` | `.codex/agents/*.toml` |
| Revisión | `/code-review` | `codex review --uncommitted` |

---

## Etapa 8 · Caso integrador: agenda de consultas de la cátedra

Una aplicación web sencilla, **de la especificación al mantenimiento**.

### Alcance

| Actor | Casos de uso |
|---|---|
| Docente | Publicar franja con cupo |
| Estudiante | Reservar franja · Cancelar reserva |
| Sistema | Rechazar si no hay cupo |

- **Versión 1:** franjas, reservas, cancelación y control de cupo.
- **Queda afuera:** avisos por correo y lista de espera (se agregan después).

### La especificación fija qué se construye antes de decidir cómo

| `spec.md` — qué y por qué | `plan.md` — cómo | `tasks.md` — pasos verificables |
|---|---|---|
| **HU-02** Como estudiante, reservo una franja con cupo disponible.<br>**CA:** si el cupo está completo, la reserva se rechaza. | Capas: Dominio, Aplicacion, Web.<br>Stack: ver abajo.<br>**Decisión:** el cupo se valida en el dominio. | T-01 Franja con cupo<br>T-02 Reservar valida el cupo<br>T-03 Cancelar libera el cupo<br>T-04 Vista de franjas |

La persona **aprueba los tres documentos** antes de que el agente escriba código (P9).

### El stack se elige por lo que el equipo puede mantener

| Criterio | Decisión | Motivo |
|---|---|---|
| Lenguaje que el equipo revisa | C# | Es el lenguaje de la materia |
| Aplicación web sencilla, sin SPA | ASP.NET Core con Razor Pages | Vistas del servidor, poca infraestructura |
| Persistencia sin servidor | SQLite | Un archivo, sin administración |
| Pruebas | xUnit | Ya se usa en las prácticas |
| Registro de la decisión | `plan.md`, sección Decisiones | La próxima sesión la encuentra |

### AGENTS.md del caso: solo lo que el código no dice

Ver [`ejemplos/agenda-consultas/AGENTS.md`](../ejemplos/agenda-consultas/AGENTS.md) y [`CLAUDE.md`](../ejemplos/agenda-consultas/CLAUDE.md) (una sola línea: `@AGENTS.md`). Sin resumen del repositorio: lo que el código ya dice no se repite (matiz de P3).

### Estructura del repositorio

```
agenda-consultas/
├── AGENTS.md, CLAUDE.md        ← indicaciones del proyecto
├── docs/                       ← spec · plan · tasks · decisiones
├── src/                        ← Dominio · Aplicacion · Web
├── tests/                      ← Agenda.Tests (xUnit)
├── .claude/  .codex/           ← hooks y subagente revisor
└── .github/workflows/          ← integración continua
```

### Cada tarea de tasks.md se implementa con un ciclo de TDD

```csharp
// tests/Agenda.Tests/FranjaTests.cs
[Fact]
public void Reservar_SinCupo_Rechaza()
{
    var franja = new Franja(cupo: 1);
    franja.Reservar("ana");
    Assert.Throws<InvalidOperationException>(
        () => franja.Reservar("luis"));
}
```

Criterio de `spec.md`: si el cupo está completo, la reserva se rechaza. Ciclo: **Rojo** (el test falla) → **Verde** (mínimo en `Franja`) → **Diff leído** (P7) → **Refactor** (tests en verde).

### Hooks verifican cada edición; la integración continua, cada push

```
Edición del agente → Hook PostToolUse → Commit y push → Integración continua → Revisor y persona
```

| Hooks locales (P4) | | `.github/workflows/ci.yml` |
|---|---|---|
| `PostToolUse` | `dotnet format` · `dotnet test --filter Rapidos` | `on: [push, pull_request]` |
| `PreToolUse` | bloquear `Migrations/*` | `dotnet build` · `dotnet test` · análisis estático sin advertencias nuevas |

La regla «no modificar migraciones aplicadas» sigue en AGENTS.md **como explicación**; el hook **la hace cumplir**. Ejemplos: [`ejemplos/agenda-consultas/`](../ejemplos/agenda-consultas/).

### MCP y skills solo cuando un problema concreto los justifica

| Necesidad | Alternativa existente | Decisión |
|---|---|---|
| Consultar la base de datos | `sqlite3` desde la terminal | Sin MCP |
| Repetir el alta de una funcionalidad | Seguir `tasks.md` | Skill después de la segunda repetición |
| Gestionar issues | `gh` desde la terminal | MCP de GitHub solo si el equipo lo necesita |
| Documentación de .NET | Documentación oficial | Sin MCP |

Cada incorporación al harness se registra en `docs/decisiones.md` con su motivo.

### Subagente revisor

Ver [`revisor.md`](../ejemplos/agenda-consultas/.claude/agents/revisor.md) (Claude Code) y [`revisor.toml`](../ejemplos/agenda-consultas/.codex/agents/revisor.toml) (Codex). El revisor **no escribió el código**; la persona **decide cada hallazgo** (P5).

### La memoria del proyecto registra cada decisión con su motivo

```markdown
## D-003 · 2026-11-02
Decisión: el cupo se valida en el dominio.
Motivo: la regla se cumple también fuera de la vista web.
Descartada: validar solo en la vista.
```

- Corrección repetida → pasa a `AGENTS.md` (P3).
- Decisión de diseño → pasa a `decisiones.md`.
- Sesión nueva → lee ambos archivos.

### Deuda técnica y sobreingeniería en cada revisión

**Lista de verificación del revisor:**

- Duplicación revisada en cada diff.
- Ninguna abstracción sin un segundo uso.
- Sin advertencias nuevas de análisis estático.
- Una tarea de refactor por iteración.

**Ejemplo:** el agente propone una interfaz `IRepositorioFranjas` con una sola implementación → se **posterga** hasta que exista una segunda implementación (escalón 1, YAGNI).

### Una funcionalidad nueva meses después empieza por la especificación

1. Sesión nueva: lee `decisiones.md` y `AGENTS.md`.
2. `spec.md`: **HU-07** lista de espera con criterios.
3. `plan.md` y `tasks.md`: actualizados y aprobados.
4. TDD por tarea: los tests viejos siguen en verde.
5. Revisor e integración continua: sin advertencias nuevas.
6. `decisiones.md`: registra la nueva decisión.

Los tests existentes protegen lo construido: si la lista de espera rompe la regla del cupo, **un test falla antes de integrar**.

### El ciclo completo

```
Especificación → Plan → Tareas → TDD → Hooks → Revisor
      ↑                                            ↓
   Memoria ← Integración ← Revisión humana ← Integración continua
```

Cada cambio recorre el ciclo completo.

---

## Las diez prácticas (P1–P10)

| | Práctica |
|---|---|
| **P1** | Toda salida se verifica. |
| **P2** | Sesión nueva con resumen si la conversación se degrada. |
| **P3** | Corrección repetida al archivo de indicaciones (solo lo que el código no dice). |
| **P4** | Regla crítica como hook. |
| **P5** | Revisa quien no escribió el código. |
| **P6** | Menor permiso necesario. |
| **P7** | Se lee cada diff (vibe coding solo en prototipos descartables). |
| **P8** | Tests antes de la implementación (salvo prototipo descartable). |
| **P9** | Especificación en proporción al riesgo. |
| **P10** | Nada sensible en aplicaciones no autorizadas. |

**Tres ideas para llevarse:**

1. El modelo predice texto: **toda salida se verifica**.
2. El **contexto y el harness** definen la calidad del resultado.
3. Quien integra el código **lo entiende y responde por él**.

---

## Novedades posteriores a la clase (octubre–noviembre 2026)

> Estado al **28/11/2026**. Los benchmarks citados por los proveedores son **declaraciones propias**, no pruebas independientes.

### Modelos lanzados en noviembre de 2026

**Tabla actualizada por familia:**

| Proveedor | Mayor capacidad | Uso general | Bajo costo y alto volumen |
|---|---|---|---|
| Anthropic | **Claude Fable 5.2** (09/11) · luego Opus 5.5 | Claude Sonnet 5.5 | Claude Haiku 5.5 |
| OpenAI | **GPT-6.2 Astra** (17/11) | **GPT-6.2 Sol** (17/11) | GPT-6 Luna |
| Google | **Gemini 4 Carbon** (10/11) · Gemini 4 Argon (13/10) | **Gemini 4 Neon** (18/11) | **Gemini 4 Hydrogen** (12/11) |

**Detalle:**

| Modelo | Fecha | Precio por 1M tokens (entrada / salida, USD) | Contexto | Notas |
|---|---|---|---|---|
| Claude Fable 5.2 | 09/11 | 8 / 40 (antes 10 / 50 en 5.1) | 1M | Nivel **Mythos**, por encima de Opus. Razona siempre; no admite forzar `tool_choice`. Disponible en Claude Code desde la 2.1.321. |
| Claude Mythos 5.2 | 09/11 | 8 / 40 | 1M | Mismo modelo que Fable 5.2 con menos salvaguardas en biología y ciberseguridad; acceso restringido a organizaciones verificadas. |
| Gemini 4 Carbon | 10/11 | 2 / 10 hasta el 30/11; luego 4 / 20 | 1M | Razonamiento profundo; foco en ingeniería de software y ciberseguridad. |
| Gemini 4 Hydrogen | 12/11 | 1,50 / 7,50 | 1M | Reemplaza la línea "Flash"; modelo por defecto del agente de Antigravity; 4 niveles de razonamiento. |
| Gemini 4 Neon | 18/11 | 3 / 15 | 1M | Uso general; puede orquestar subagentes Hydrogen en paralelo. |
| GPT-6.2 Astra | 17/11 | 8 / 40 | 1,05M | Disponible en Codex. |
| GPT-6.2 Sol | 17/11 | 2 / 10 | 1,05M | Disponible en Codex. |

**Otros lanzamientos de noviembre:** Kimi K3.1 Pro (Moonshot, pesos abiertos), Meta Muse Ember (09/11, modelo chico), Qwen4-Max (Alibaba, 16/11), Microsoft MAI Code 2 (17/11, específico para código), GLM-5.4 (Z.ai, 23/11).

**Retiros y cambios con fecha:**

- **30/11/2026:** se retira Claude Sonnet 4.5; se elimina el *fast mode* de Opus 4.8 en Claude Code.
- **01/12/2026:** se duplican los precios de Gemini 4 Carbon y Argon.
- **11/12/2026:** OpenAI apaga `gpt-5`, `gpt-5-mini`, `gpt-5-nano`, `gpt-5-pro`, `o3` y `o3-pro`.
- **22/01/2027:** se retira Claude Opus 4.5.

> **Lección para la materia:** en un mes cambió la mitad de la tabla. Lo que se mantiene es el **criterio** (capacidad vs. costo vs. volumen, elegir por tarea) y la práctica de **fijar el modelo por nombre y fecha** en proyectos que deben ser reproducibles.

### Herramientas de programación

**Claude Code** (2.1.308 → 2.1.32x):

- Endurecimiento de sandbox y permisos; `blockWritesOutsideWorkingDirectories`.
- `ultrathink` ejecuta el turno con esfuerzo **xhigh**; variable `CLAUDE_CODE_SUBAGENT_EFFORT` para fijar el esfuerzo de los subagentes.
- Modo no interactivo (`claude -p`) devuelve código de salida 1 ante errores (útil en CI).
- Hooks del Agent SDK pueden **bloquear** una acción si fallan (`onFailure: "block"`).
- Servidores MCP pueden pedir datos al usuario mediante formularios.

**Codex** (0.166 → 0.170):

- DevDay 2026 (29/09): CLI renovada, **entornos en la nube** reutilizables (Codex Cloud) y revisiones de código automáticas.
- 0.168/0.169 (13/11): paneles de conversación lateral, centro de control de agentes, configuración de proveedores de modelos desde la terminal.

**Google Antigravity:**

- **Orchestrator** (12/11): alterna automáticamente entre Gemini 4 Carbon (planificación) y Hydrogen (ejecución) dentro de una misma tarea, para reducir costo y tiempo.
- **`/swarm`:** equipos de agentes en paralelo sobre varios *worktrees* para tareas de ingeniería grandes.

**GitHub Copilot** (GitHub Universe, 28/10/2026):

- **Copilot Fusion:** elige qué modelo (o combinación) resuelve cada paso de una tarea según lo que requiere (razonamiento, generación, depuración, herramientas).
- **Copilot Projects:** sesiones de agentes en paralelo sobre varios repositorios, con continuidad entre app, VS Code, terminal y web.
- **Agent Plugins 1.0** (agosto 2026): un plugin construido una vez funciona en varias herramientas compatibles.
- **Octoverse 2026:** en septiembre, **más del 40 % de los pull requests empezó con un borrador de un agente** (17 % en marzo).

### Estándares

| Estándar | Novedad |
|---|---|
| **Agent Skills** | Donado por Anthropic a la AAIF el **22/10/2026**. El formato `SKILL.md` no cambia (solo `name` y `description` obligatorios); cambia la gobernanza: versiones, propuestas formales y guía de seguridad. |
| **AAIF** | Pasa a **10 proyectos**: A2A, Agent Router, agentgateway, AGENTS.md, goose, MCP, y los nuevos Agent Skills, Open Responses (OpenAI), OpenEnv (Hugging Face) y OpenSandbox (Alibaba). |
| **MCP 2026-07-28** | Núcleo sin estado (petición/respuesta), solicitudes de varias idas y vueltas, enrutamiento por encabezados, listas cacheables, autorización endurecida (validación obligatoria del parámetro `iss`) y marco formal de extensiones. Ventana de 12 meses para abandonar versiones anteriores. |
| **AGENTS.md** | Más de 60.000 repositorios lo usan. Claude Code lo lee desde la 2.1.277 si no hay CLAUDE.md. |
| **Spec Kit** | Versión 1.x estable (1.0.11 el 24/09/2026); integraciones con más de 30 agentes. |

---

## Conceptos complementarios

Conceptos que no estaban en la clase o aparecieron después, y conviene incorporar.

### 1. Esfuerzo de razonamiento

Los modelos actuales "piensan" (generan tokens de razonamiento internos) antes de responder. El **nivel de esfuerzo** (*effort*: `low`, `medium`, `high`, `xhigh`, `max`) regula cuánto razonan.

- Más esfuerzo → mejores resultados en tareas difíciles, **más costo y latencia** (los tokens de razonamiento se facturan como salida).
- Se elige por tarea, igual que el modelo: una búsqueda simple no necesita `xhigh`.
- En subagentes conviene fijarlo explícitamente (p. ej., revisor con esfuerzo alto, buscador con esfuerzo bajo).

### 2. Enrutamiento y orquestación multimodelo

En lugar de un único modelo para toda la tarea, el harness **asigna modelos por paso**: uno caro para planificar y revisar, uno barato y rápido para ejecutar pasos mecánicos (Copilot Fusion, Antigravity Orchestrator, subagentes con otro modelo).

Relación con la materia: es una aplicación del patrón **Strategy** a nivel de sistema (la estrategia de resolución cambia según el paso), y un ejemplo de **costo vs. calidad** como criterio de diseño.

### 3. Equipos de agentes en paralelo y worktrees

Varios agentes trabajan a la vez, cada uno en su **git worktree** (copia de trabajo aislada de la misma rama o de ramas distintas), y un orquestador integra.

- Conviene cuando las tareas son **independientes**.
- **Cuidado:** el estudio *CooperBench* (2026) encontró tasas de éxito **≈ 30 % menores** cuando los agentes colaboran en una tarea que cuando la resuelven solos. Coordinar sigue siendo difícil: más agentes no es automáticamente mejor.

### 4. Agentes asíncronos en la nube

El agente corre en un entorno remoto, sin la computadora del desarrollador encendida, y entrega un **pull request** para revisar (Codex Cloud, Copilot coding agent, sesiones en la nube de Claude Code).

- El flujo base no cambia: el PR **se revisa como cualquier otro** (P5, P7).
- El entorno remoto debe tener **solo los secretos y permisos necesarios** (P6, P10).

### 5. Seguridad: inyección de prompts y trifecta letal

**Inyección de prompts:** texto no confiable (un issue, una página web, un archivo, la respuesta de un servidor MCP) contiene instrucciones que el modelo termina siguiendo. El modelo procesa instrucciones y datos **por el mismo canal**, así que no hay una separación garantizada. OWASP la ubica como la vulnerabilidad n.º 1 de aplicaciones con LLM.

**Trifecta letal** (Simon Willison, 2025): un agente es explotable para robar datos cuando combina:

1. Acceso a **datos privados**,
2. Exposición a **contenido no confiable**,
3. Capacidad de **comunicarse hacia afuera** (red, correo, issues públicos).

Un agente de programación casi siempre cumple (1), así que la defensa consiste en **cortar (2) o (3)**:

| Medida | Práctica relacionada |
|---|---|
| Sandbox y red restringida por defecto | P6 |
| Hooks `PreToolUse` que bloquean comandos y destinos | P4 |
| Instalar solo skills, plugins y servidores MCP de origen conocido y **leer lo que ejecutan** | P6, P10 |
| No poner credenciales en el contexto | P10 |
| Revisión humana de todo cambio que llega desde un agente | P5, P7 |

**Cadena de suministro:** skills, plugins y servidores MCP son **código y texto que el agente ejecuta o obedece**. Se tratan como dependencias: origen conocido, versión fijada, revisión.

### 6. Protocolos entre agentes: A2A vs. MCP

- **MCP:** agente ↔ **herramientas y datos**.
- **A2A** (*Agent2Agent*, hoy en la AAIF): agente ↔ **otro agente** (descubrir capacidades, delegar tareas, intercambiar resultados).

### 7. Plugins y marketplaces

Un **plugin** empaqueta varias piezas del harness (skills, hooks, subagentes, servidores MCP, comandos) para instalarlas juntas. Facilita compartir la configuración de un equipo, pero **amplía la superficie de riesgo**: un plugin puede traer hooks que se ejecutan solos.

### 8. Evaluación de agentes

Los modelos y agentes se comparan con **benchmarks** (SWE-bench, Terminal-Bench, MCP Atlas, Agent Arena, índices de Artificial Analysis). Criterios para leerlos:

- ¿Quién lo midió? Las cifras de los anuncios son del proveedor.
- ¿Mide la tarea que me interesa? (Un benchmark de terminal no dice nada de C# con xUnit.)
- ¿Cuánto costó llegar al resultado? (Tokens, tiempo, esfuerzo usado.)
- La mejor evaluación para un equipo son **sus propios tests** sobre **sus propias tareas**.

---

## Glosario

| Término | Definición |
|---|---|
| **A2A** | Protocolo abierto para que agentes se comuniquen entre sí. |
| **AAIF** | Agentic AI Foundation (Linux Foundation). Administra MCP, AGENTS.md, Agent Skills, A2A y otros estándares. |
| **Agente** | Modelo que trabaja en bucle con herramientas hasta cumplir un objetivo. |
| **AGENTS.md** | Archivo abierto de indicaciones del proyecto para agentes de programación. |
| **Alucinación** | Respuesta falsa con apariencia correcta. |
| **CLAUDE.md** | Archivo de indicaciones del proyecto para Claude Code. |
| **Corpus** | Conjunto de documentos propios usado en RAG. |
| **Deuda técnica** | Costo futuro de los atajos y de las decisiones que dificultan modificar el código. |
| **Diff** | Diferencias entre la versión anterior y la nueva del código. |
| **Embedding** | Vector numérico que representa el significado de un fragmento. |
| **Esfuerzo (effort)** | Cuánto razona un modelo antes de responder; afecta calidad, costo y latencia. |
| **Fecha de corte** | Último momento cubierto por el entrenamiento. |
| **Harness** | Todo lo que rodea al modelo en un agente: decide qué ve, qué puede hacer y qué se verifica. |
| **Hook** | Script que se ejecuta en un evento del ciclo del agente. |
| **Ingeniería de contexto** | Decidir qué entra al contexto y qué queda afuera. |
| **Inyección de prompts** | Instrucciones maliciosas escondidas en contenido que el agente lee. |
| **LLM** | Modelo de lenguaje de gran tamaño; genera texto prediciendo el siguiente token. |
| **MCP** | Model Context Protocol: protocolo abierto para conectar agentes con herramientas y datos. |
| **Memoria del proyecto** | Archivos que conservan decisiones y convenciones entre sesiones. |
| **Plugin** | Paquete que agrupa skills, hooks, subagentes y servidores MCP. |
| **Programación agéntica** | Delegar tareas completas a un agente, con supervisión humana. |
| **Prompt** | El pedido de cada turno. |
| **RAG** | Generación aumentada por recuperación: el modelo consulta un corpus antes de responder. |
| **Sandbox** | Entorno que limita lo que el agente puede leer, escribir o ejecutar. |
| **SDD** | Desarrollo guiado por especificación: spec → plan → tareas → código. |
| **Skill** | Procedimiento empaquetado que el agente carga cuando lo necesita. |
| **Sobreingeniería** | Complejidad que la tarea no requiere. |
| **Subagente** | Agente con contexto propio que devuelve un resultado acotado a un orquestador. |
| **TDD** | Desarrollo guiado por tests: rojo → verde → refactor. |
| **Temperatura** | Grado de azar al elegir el próximo token. |
| **Token** | Unidad en la que se parte el texto para el modelo. |
| **Transformer** | Arquitectura de red neuronal basada en atención (2017). |
| **Trifecta letal** | Datos privados + contenido no confiable + comunicación externa: combinación que hace explotable a un agente. |
| **Ventana de contexto** | Todo lo que el modelo recibe en una interacción, medido en tokens. |
| **Vibe coding** | Aceptar código generado sin leerlo en detalle; solo para prototipos descartables. |
| **Worktree** | Copia de trabajo adicional de un repositorio git; permite agentes en paralelo sin pisarse. |
| **YAGNI** | *You Aren't Gonna Need It*: no construir lo que todavía no hace falta. |

---

## Fuentes

### De la clase

**Modelos (2026):** TechNews, Claude Opus 5.5 (23/09/2026) · INSIDE, Claude Sonnet 5.5 (29/09/2026) · Changelog Claude Code 2.1.293, Haiku 5.5 (07/10/2026) · Presenc AI, línea de modelos Gemini (01/10/2026) · TechNews, GPT-6 Sol y Luna (23/09/2026) · Codex CLI 0.161.0, GPT-6.1 Sol por defecto (07/10/2026).

**Herramientas (2026):** documentación oficial de Claude Code (memoria, AGENTS.md e importaciones; modos de permiso; skills; hooks) · documentación oficial de Codex (comandos, AGENTS.md, hooks, subagentes).

**Estándares:** OpenAI, Agentic AI Foundation y AGENTS.md (09/12/2025) · Especificación MCP 2026-07-28 · Agent Skills, estándar abierto (18/12/2025) · GitHub Spec Kit, historia y versión 1.0.0 · Spec Kit PR 2699, SDD selectivo (26/05/2026) · [agents.md](https://agents.md).

**Estudio y cursada:** Gloaguen et al., *Evaluating AGENTS.md*, arXiv 2602.11988v2 (23/06/2026) · Böckeler, *Harness engineering*, martinfowler.com (02/04/2026) · Osmani, *Agent Harness Engineering* (19/04/2026) · *Harness Engineering*, arXiv 2609.00006 · Google Workspace Updates, NotebookLM en Classroom (27/04/2026) · Glasp, comparación de modos de estudio (2026) · Fowler, *Technical Debt* y *Yagni* · Ley 25.326 de Protección de los Datos Personales.

**Historia:** Vaswani et al., *Attention Is All You Need* (2017) · Lewis et al., *Retrieval-Augmented Generation* (2020) · Brown et al., *Language Models are Few-Shot Learners* (2020) · Yao et al., *ReAct* (2022) · OpenAI, *Introducing ChatGPT* (30/11/2022) · OpenAI, *Function calling* (13/06/2023) · Anthropic, *Introducing the Model Context Protocol* (25/11/2024) · Karpathy en X, vibe coding (02/02/2025) · Willison, *Context engineering* (27/06/2025) · GitHub Blog, *Spec-driven development* (02/09/2025) · Anthropic, *Introducing Agent Skills* (16/10/2025).

### Agregadas en la actualización (noviembre 2026)

- Changelog oficial de Claude Code — <https://code.claude.com/docs/en/changelog>
- Claude World, *What's New in Claude Code: November 2026 (v2.1.308–2.1.318)* — <https://claude-world.com/articles/claude-code-november-2026-whats-new/>
- Simon Willison, AGENTS.md en Claude Code 2.1.277 (18/09/2026) — <https://simonwillison.net/2026/Sep/18/thariq-shihipar/>
- TecAdmin, *November 2026 AI Model Releases* — <https://tecadmin.net/november-2026-ai-model-releases/>
- LLM Gateway, línea de tiempo de modelos — <https://llmgateway.io/timeline>
- Google Antigravity, *Gemini 4 Hydrogen and Orchestrator* — <https://antigravity.google/blog/gemini-4-hydrogen-in-google-antigravity>
- The New Stack, Gemini 4 y Orchestrator (12/11/2026) — <https://thenewstack.io/?p=22843541>
- The Next Web, Copilot Fusion y Octoverse 2026 — <https://thenextweb.com/news/github-universe-copilot-fusion-octoverse-agents>
- InfoWorld, Copilot multiagente y CooperBench — <https://www.infoworld.com/article/4242710/github-bets-on-multi-agent-software-development-with-copilot-overhaul.html>
- Havoptic, Codex CLI noviembre 2026 — <https://www.havoptic.com/releases/openai-codex/2026/11>
- Anthropic, *Donating Agent Skills to the Agentic AI Foundation* (22/10/2026) — <https://www.anthropic.com/news/donating-agent-skills-to-the-agentic-ai-foundation>
- AAIF, *Agent Skills: Sharing Team Expertise Across AI Agents* — <https://aaif.io/blog/agent-skills-sharing-team-expertise-across-ai-agents>
- Developers Digest, *Agent Skills Moves to the AAIF* — <https://www.developersdigest.tech/blog/agent-skills-agentic-ai-foundation-what-changes-2026>
- Blog de MCP — <https://blog.modelcontextprotocol.io/>
- Anthropic, *Bringing MCP 2026-07-28 to Claude* — <https://claude.com/blog/bringing-mcp-2026-07-28-to-claude>
- GitHub Spec Kit — <https://github.github.com/spec-kit/>
- Maloyan y Namiot, *Prompt Injection Attacks on Agentic Coding Assistants*, arXiv 2601.17548 — <https://arxiv.org/abs/2601.17548>
- Help Net Security, OWASP y la inyección de prompts en producción (06/2026) — <https://helpnetsecurity.com/2026/06/11/owasp-prompt-injection-ai-security-failures>
- Software Mansion, *Agentic Engineering: Security* (trifecta letal) — <https://agentic-engineering.swmansion.com/becoming-productive/security/>
