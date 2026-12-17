# IA generativa y programación agéntica (2026)

> Material de consulta de la asignatura Complejidad Temporal y Patrones de Diseño (CTyPDS), Ingeniería en Informática, Universidad Nacional Arturo Jauretche (UNAJ).
> Autor: Ing. Mauro Gómez. Basado en la presentación *IA generativa y programación agéntica en 2026* (segundo cuatrimestre de 2026), con información actualizada al 16/12/2026.

El documento sigue el orden de la clase. Las etapas 1 a 3 explican qué es un modelo de lenguaje y cómo funciona; las etapas 4 y 5 tratan su uso con criterio profesional; las etapas 6 a 8 sintetizan los conceptos y los aplican a un caso. Las secciones finales reúnen las novedades posteriores a la clase, conceptos complementarios, un glosario y las fuentes.

Los conceptos aquí descriptos tienden a mantenerse, mientras que los nombres de modelos, las versiones y los comandos cambian con frecuencia semanal. Por ese motivo, cada tabla que menciona productos indica la fecha a la que corresponde su contenido.

## Índice

1. [Cómo funciona un modelo de lenguaje](#etapa-1--cómo-funciona-un-modelo-de-lenguaje)
2. [Cómo se le comunica una tarea al modelo](#etapa-2--cómo-se-le-comunica-una-tarea-al-modelo)
3. [Del chat a la ejecución de tareas](#etapa-3--del-chat-a-la-ejecución-de-tareas)
4. [Cómo se organiza el trabajo](#etapa-4--cómo-se-organiza-el-trabajo)
5. [Calidad y responsabilidad](#etapa-5--calidad-y-responsabilidad)
6. [Cuándo apareció cada concepto](#etapa-6--cuándo-apareció-cada-concepto)
7. [Dos herramientas, una misma tarea](#etapa-7--dos-herramientas-una-misma-tarea)
8. [Caso integrador: agenda de consultas](#etapa-8--caso-integrador-agenda-de-consultas-de-la-cátedra)
9. [Las diez prácticas (P1-P10)](#las-diez-prácticas-p1-p10)
10. [Novedades posteriores a la clase (octubre a diciembre de 2026)](#novedades-posteriores-a-la-clase-octubre-a-diciembre-de-2026)
11. [Conceptos complementarios](#conceptos-complementarios)
12. [Glosario](#glosario)
13. [Fuentes](#fuentes)
14. [Cómo citar este documento](#cómo-citar-este-documento)

## Etapa 1 · Cómo funciona un modelo de lenguaje

Conceptos definidos en esta etapa: token, modelo de lenguaje, ventana de contexto y alucinación.

### Generación de texto por predicción del siguiente token

Un **modelo de lenguaje** de gran tamaño (LLM, *Large Language Model*) produce texto prediciendo el próximo token a partir de todos los anteriores, y repite esa operación hasta completar la respuesta. A diferencia de un buscador, no recupera respuestas almacenadas.

![Diagrama en cinco etapas: Entrada (texto escrito hasta ahora) → Tokens (el texto se parte en unidades) → Transformer (pondera cada token según los anteriores) → Probabilidades (una por cada token candidato) → Token elegido (se agrega al final del texto). Una flecha de regreso indica que el proceso se repite con el texto ampliado hasta completar la respuesta. Ejemplo: con «int total = a +» el modelo asigna probabilidades a b, 1, c… y elige b.](img/etapa1-prediccion-del-siguiente-token.svg)

Por ejemplo, ante el texto `int total = a + ▮`, el modelo asigna una probabilidad a cada candidato posible (`b`, `1`, `c`, entre otros) y elige uno. Los porcentajes del diagrama son ilustrativos.

Un **token** es la unidad en la que se divide el texto: puede ser una palabra, una parte de una palabra o un símbolo. El **Transformer** es la arquitectura de red neuronal que usan estos modelos; mediante el mecanismo de *atención*, pondera cada token en función de los anteriores (Vaswani et al., 2017).

### Ventana de contexto, temperatura y fecha de corte

| Concepto | Definición | Consecuencia práctica |
|---|---|---|
| Ventana de contexto | Conjunto de información que el modelo recibe en una interacción, medido en tokens. Su capacidad es limitada. | La información posterior al entrenamiento, o propia de un proyecto, solo llega al modelo si se incluye en el contexto. |
| Temperatura | Grado de aleatoriedad en la elección del próximo token. | Explica por qué un mismo pedido produce respuestas distintas. |
| Fecha de corte | Último momento cubierto por los datos de entrenamiento. | Lo aprendido queda fijo; la información más reciente debe aportarse en el contexto. |

Al 28/11/2026, varios modelos de razonamiento recientes no admiten que el usuario ajuste `temperature`, `top_p` o `top_k`. En el caso de Claude Fable 5.2, el modelo razona siempre y el proveedor recomienda omitir esos parámetros. La aleatoriedad persiste, pero queda bajo el control del proveedor (véase [Esfuerzo de razonamiento](#1-esfuerzo-de-razonamiento)).

### Alucinaciones

Una **alucinación** es una respuesta falsa que tiene apariencia correcta. El siguiente fragmento, sugerido por un modelo, invoca un método inexistente:

```csharp
// Sugerencia del modelo
var lista = new List<int> { 3, 1, 2 };
lista.SortDescendingFast();   // ❌ no existe en .NET: no compila
Console.WriteLine(lista[0]);
```

Las alucinaciones se detectan mediante verificación. La compilación revela el error antes de ejecutar el programa; los tests comprueban que el comportamiento coincida con lo pedido; y la documentación oficial permite confirmar la existencia de cualquier API dudosa.

> **P1 · Toda salida se verifica.**

### Familias de modelos según costo y capacidad

Cada proveedor ofrece una familia de modelos compuesta, en general, por uno de mayor capacidad, uno de uso general y uno de bajo costo orientado a grandes volúmenes. La elección del modelo depende de la tarea, y ese criterio sigue siendo válido aunque los productos de la tabla cambien en pocas semanas.

Modelos vigentes en la fecha de la clase (octubre de 2026):

| Proveedor | Mayor capacidad | Uso general | Bajo costo y alto volumen |
|---|---|---|---|
| Anthropic | Claude Opus 5.5 (22/09) | Claude Sonnet 5.5 (28/09) | Claude Haiku 5.5 (07/10) |
| OpenAI | GPT-6 Astra | GPT-6.1 Sol (por defecto en Codex CLI, 07/10) | GPT-6 Luna (22/09) |
| Google | Gemini 3.1 Pro (vista previa) | Gemini 3.8 Flash (02/09) | Gemini 3.5 Flash-Lite (21/07) |

La tabla actualizada al 16/12/2026 se encuentra en [Modelos lanzados en noviembre y diciembre de 2026](#modelos-lanzados-en-noviembre-y-diciembre-de-2026).

## Etapa 2 · Cómo se le comunica una tarea al modelo

Conceptos definidos en esta etapa: chat, prompt, indicaciones, ingeniería de contexto y RAG.

### El historial de un chat

El modelo no conserva memoria entre turnos. En cada turno, la aplicación de chat le reenvía el historial completo junto con el nuevo pedido:

![Tres filas, una por turno: en el turno 1 el modelo recibe prompt 1; en el turno 2, prompt 1, respuesta 1 y prompt 2; en el turno 3, cinco bloques que ocupan el 96 % de la ventana de contexto](img/etapa2-historial-del-chat.svg)

Se denomina **prompt** al pedido de cada turno. A medida que el historial crece, aumentan el ruido y el costo, y la calidad de las respuestas puede degradarse.

> **P2 · Si la conversación se degrada, se abre una sesión nueva con un resumen de lo decidido.**

### Estructura de un buen prompt

Un prompt bien formulado indica el objetivo, el contexto, las restricciones, el criterio de éxito y el formato esperado de la respuesta. La comparación siguiente muestra la diferencia:

| Pedido vago | Pedido claro |
|---|---|
| `Resolver el ejercicio 4.` | Objetivo: implementar `OrdenPorDuracion` como Strategy en C#.<br>Contexto: `Playlist.cs` y `Cancion.cs`.<br>Restricciones: sin LINQ; no modificar `Cancion`.<br>Éxito: pasan los tests de `PlaylistTests`.<br>Formato: plan y complejidad antes del código. |
| El modelo debe suponer el lenguaje, las restricciones y la forma de verificación. | Ningún aspecto queda librado a la suposición. |

### Capas del contexto

El modelo responde a todo el contexto que recibe, el cual se organiza en capas:

![Ventana de contexto con cinco capas apiladas: indicaciones del sistema (las define la aplicación), indicaciones del proyecto (las define el equipo en AGENTS.md o CLAUDE.md), documentos aportados, historial y pedido actual; todas compiten por el mismo espacio](img/etapa2-capas-del-contexto.svg)

La **ingeniería de contexto** consiste en decidir qué información entra al contexto y cuál queda afuera, ya que el ruido adicional empeora las respuestas. El término se popularizó en junio de 2025 como evolución de la "ingeniería de prompts".

### Generación aumentada por recuperación (RAG)

En la técnica **RAG** (*Retrieval-Augmented Generation*), el modelo consulta un corpus propio antes de responder. El proceso tiene dos fases: una indexación, que se realiza una sola vez, y una consulta, que se repite con cada pregunta.

![RAG en dos fases. Indexación, una vez: corpus, fragmentos, embeddings e índice. Consulta, con cada pregunta: pregunta, búsqueda en el índice, contexto con pregunta y fragmentos, y respuesta con cita a la fuente](img/etapa2-rag.svg)

El **corpus** es el conjunto de documentos propios. Un **embedding** es un vector numérico que representa el significado de un fragmento, de modo que los textos de significado parecido quedan próximos entre sí.

### Modos de estudio y cuadernos con fuentes propias

| Aplicación | Funcionamiento | Uso recomendado en la cursada |
|---|---|---|
| ChatGPT Study Mode | Guía al estudiante con preguntas en lugar de dar la respuesta | Comprender un tema nuevo paso a paso |
| Claude Learning Mode | Exige que el estudiante desarrolle su propio razonamiento | Practicar la justificación de una solución |
| Gemini Guided Learning | Ofrece explicaciones guiadas con preguntas de control | Repasar conceptos antes de una práctica |
| NotebookLM | Responde únicamente a partir de las fuentes cargadas (RAG) | Estudiar con las teóricas y prácticas de la materia |

## Etapa 3 · Del chat a la ejecución de tareas

Conceptos definidos en esta etapa: uso de herramientas, agente, archivos de indicaciones, MCP, skills, hooks, subagentes y harness.

### Uso de herramientas (*tool use* o *function calling*)

El modelo no ejecuta acciones por sí mismo: solicita acciones que luego ejecuta un programa.

![Diagrama de secuencia entre modelo, programa y entorno: el modelo solicita ejecutar dotnet test, el programa ejecuta el comando, el entorno devuelve que 2 tests fallan, el programa entrega el resultado al modelo y el modelo responde con datos reales](img/etapa3-uso-de-herramientas.svg)

Una **herramienta** es una función, con nombre y parámetros, que el programa pone a disposición del modelo. Productos como Claude Code o Codex se denominan **herramientas de programación** (*coding agents*).

### El ciclo del agente

![A la izquierda, el ciclo del agente: planificar, actuar y observar, en bucle hasta cumplir el objetivo. A la derecha, el espectro de autonomía en barras crecientes: autocompletado, chat, asistente en el editor y agente; más autonomía implica más supervisión necesaria](img/etapa3-ciclo-del-agente.svg)

Un **agente** es un modelo que trabaja en un ciclo de planificación, acción y observación, con acceso a herramientas, hasta cumplir un objetivo. La **programación agéntica** consiste en delegar tareas completas a un agente bajo supervisión humana.

Las herramientas pueden ordenarse según su grado de autonomía, desde el autocompletado, pasando por el chat y el asistente integrado en el editor, hasta el agente. Cuanto mayor es la autonomía, mayor es la supervisión que requiere.

### Archivos de indicaciones: AGENTS.md y CLAUDE.md

```
mi-proyecto/
├── AGENTS.md     ← convenciones generales (formato abierto)
├── CLAUDE.md     ← equivalente específico de Claude Code
├── README.md
├── src/
└── tests/
```

**AGENTS.md** es un formato abierto publicado en agosto de 2025. Desde el 09/12/2025 lo administra la Agentic AI Foundation (AAIF), dependiente de la Linux Foundation, y lo leen Codex, Cursor, Gemini CLI, GitHub Copilot y más de 30 herramientas.

**CLAUDE.md** es el archivo equivalente para Claude Code. A partir de la versión 2.1.277 (18/09/2026), Claude Code lee AGENTS.md cuando el proyecto no tiene CLAUDE.md; este comportamiento se configura en `/config` → *Project instructions*. Para que ambas herramientas lean las mismas reglas, basta con un `CLAUDE.md` que contenga la línea `@AGENTS.md`.

> **P3 · Una corrección que se repite pasa al archivo de indicaciones.**

### Extensión y autoría de los archivos de indicaciones

Gloaguen et al. (ETH Zürich y LogicStar, *Evaluating AGENTS.md*, arXiv 2602.11988v2) midieron la tasa de resolución promedio de cuatro agentes en tres condiciones:

| Condición | Tasa de resolución |
|---|---|
| Sin archivo de indicaciones | 59,6 % |
| Archivo generado por un LLM | 57,8 % |
| Archivo escrito por el equipo | 61,9 % |

El archivo generado por un LLM, además, aumentó el costo de procesamiento en aproximadamente un 20 %.

Este resultado precisa el alcance de P3: al archivo deben pasar las reglas que el código no expresa, y no un resumen del repositorio. Un archivo generado automáticamente (por ejemplo, con `/init`) debe revisarse y recortarse.

### MCP: conexión de agentes con herramientas y datos

**MCP** (*Model Context Protocol*) es un protocolo abierto mediante el cual el agente, en el rol de cliente MCP, se conecta a servidores MCP que dan acceso a repositorios, bases de datos, gestores de tareas, navegadores, documentación o archivos.

![El agente, como cliente MCP, se conecta mediante el protocolo MCP a seis servidores: repositorio, base de datos, gestor de tareas, navegador, documentación y archivos; cada servidor amplía lo que el agente puede leer y hacer](img/etapa3-mcp.svg)

| Ventaja | Riesgo |
|---|---|
| Basta una integración por servicio, válida para cualquier agente compatible. | Cada servidor amplía lo que el agente puede leer y hacer. |
| La especificación vigente, **2026-07-28**, define un núcleo sin estado: cada solicitud lleva todo su contexto. | Solo deben instalarse servidores de origen conocido. |

Anthropic publicó MCP el 25/11/2024 y lo donó a la AAIF en diciembre de 2025.

### Skills: procedimientos de carga progresiva

Una **skill** es un procedimiento empaquetado que el agente carga solo cuando la tarea lo requiere.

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

El mecanismo se denomina carga progresiva: en el contexto permanecen siempre el nombre y la descripción de cada skill, que ocupan pocas líneas, y el contenido completo se incorpora cuando la tarea lo necesita.

![La ventana de contexto contiene siempre el nombre y la descripción de cada skill de la carpeta .claude/skills/; el contenido completo de SKILL.md de una skill entra al contexto solo cuando la tarea lo requiere](img/etapa3-skills-carga-progresiva.svg)

| Herramienta | Ubicación en el proyecto |
|---|---|
| Claude Code | `.claude/skills/<nombre>/SKILL.md` |
| Codex | `.agents/skills/<nombre>/SKILL.md` |

Anthropic presentó Agent Skills el 16/10/2025, lo publicó como estándar abierto el 18/12/2025 y lo donó a la AAIF el 22/10/2026.

### Hooks: scripts asociados a eventos

Un **hook** ejecuta un script cuando ocurre un evento del ciclo del agente, con independencia de que el modelo recuerde hacerlo.

![Línea de tiempo de una sesión con los eventos SessionStart, PreToolUse, uso de la herramienta, PostToolUse y Stop; cada evento ejecuta un hook, y PreToolUse puede bloquear la acción](img/etapa3-hooks.svg)

| Evento | Momento | Uso típico |
|---|---|---|
| `SessionStart` | Inicio de sesión | Cargar el contexto del proyecto |
| `PreToolUse` | Antes de usar una herramienta | Bloquear `rm -rf` o archivos protegidos |
| `PostToolUse` | Después de editar | Formatear y ejecutar el linter |
| `Stop` | Al terminar la tarea | Ejecutar los tests y avisar |

> **P4 · Una regla crítica se implementa como hook, no como indicación.** Una indicación puede no cumplirse; un hook se ejecuta en cada evento.

El repositorio incluye ejemplos en [`ejemplos/claude/settings.json`](../ejemplos/claude/settings.json).

### Subagentes

Un **subagente** trabaja con un contexto propio y devuelve un resultado acotado a un agente orquestador, que divide el trabajo, lo delega e integra los resultados.

![Un orquestador delega tareas a cuatro subagentes con contexto propio (investigador, implementador, verificador y revisor), y cada uno le devuelve un resultado acotado](img/etapa3-subagentes.svg)

| Casos en que conviene | Casos en que no conviene |
|---|---|
| Cuando hay que leer mucho material para extraer poca información. | Cuando la tarea es pequeña o está muy acoplada, porque cada subagente empieza sin contexto previo. |
| Cuando las tareas son independientes. | |
| Cuando se necesita una revisión libre del sesgo de autor. | |

> **P5 · El código lo revisa alguien que no lo escribió.**

### Memoria del proyecto

Sin un mecanismo de memoria, cada sesión obliga a explicar nuevamente todo el proyecto. Existen dos formas de conservar información entre sesiones. Los archivos versionados (por ejemplo, `docs/decisiones.md`) son escritos y revisados por el equipo, y se revisan en los pull requests del mismo modo que el código. Las memorias automáticas son notas que toma cada herramienta; requieren revisión periódica, porque una memoria desactualizada induce errores.

### Permisos y sandbox

| Nivel | Uso | Claude Code | Codex |
|---|---|---|---|
| Solo lectura | Explorar y planificar | modo plan | `--sandbox read-only` |
| Edición del proyecto | Editar y ejecutar en el repo | `acceptEdits` | `--sandbox workspace-write` |
| Clasificador por acción | Un modelo revisa cada acción | modo automático | — |
| Sin restricciones | Solo en un entorno aislado | `bypass` | `--yolo` |

> **P6 · Se concede el menor permiso necesario.**

El modo automático es el modo inicial de Claude Code desde la versión 2.1.283, pero no satisface P6 por sí solo: para explorar conviene el modo plan, y en ningún caso reemplaza la lectura de cada cambio. La versión 2.1.314 incorporó la opción `permissions.blockWritesOutsideWorkingDirectories`, que hace que las herramientas de escritura rechacen rutas fuera de los directorios de trabajo en cualquier modo de permiso.

### El agente como modelo más harness

![Tres capas anidadas: en el centro, el modelo; alrededor, el harness de la herramienta (bucle del agente e indicaciones del sistema); por fuera, el harness del equipo (AGENTS.md, skills, MCP, hooks, subagentes, memoria y permisos)](img/etapa3-harness.svg)

Se llama **harness** a todo lo que rodea al modelo dentro de un agente. El harness determina qué información ve el modelo, qué acciones puede realizar y qué resultados se verifican. Por eso, dos agentes que usan el mismo modelo pueden tener rendimientos distintos.

### Herramientas de programación disponibles

Las herramientas principales adoptan los mismos estándares y se diferencian en el entorno donde trabajan:

| Herramienta | Entorno de trabajo | Lee AGENTS.md | Adopta Agent Skills |
|---|---|---|---|
| Claude Code | Terminal, IDE, escritorio y web | Sí, si no hay CLAUDE.md | Sí |
| Codex | CLI, IDE, escritorio y nube | Sí | Sí |
| Gemini CLI | Terminal | Sí | Sí |
| GitHub Copilot | Editor y GitHub | Sí | Sí |
| Cursor | Editor | Sí | Sí |

En noviembre de 2026 también estaban activas Google Antigravity (un IDE de Google diseñado en torno al agente, al que su fabricante denomina "agent-first"), OpenCode, Devin, Kiro y Grok Build.

## Etapa 4 · Cómo se organiza el trabajo

Conceptos definidos en esta etapa: flujo base, TDD, vibe coding, SDD e integración continua.

### Flujo base

![Flujo base en cinco pasos: explorar, planificar, implementar, verificar y confirmar; si la verificación falla o el trabajo se desvía, se vuelve al plan](img/etapa4-flujo-base.svg)

Un **diff** muestra las diferencias entre la versión anterior y la nueva del código.

> **P7 · Se lee cada diff antes de confirmar.**

### Desarrollo guiado por tests (TDD)

En TDD, los tests definen cuándo una tarea está terminada. El ciclo tiene tres fases, y en cada una la persona y el agente cumplen roles distintos:

![Ciclo de TDD en tres fases: rojo, verde y refactor, con el rol de la persona, del agente y de los tests en cada fase](img/etapa4-ciclo-tdd.svg)

| Fase | Contenido | Distribución de roles |
|---|---|---|
| Rojo | Se escribe un test que falla. | La persona define el caso; el agente puede proponer otros. |
| Verde | Se escribe el código mínimo que lo hace pasar. | El agente implementa; la persona lee el diff. |
| Refactor | Se mejora el código sin alterar su comportamiento. | El agente propone; los tests confirman. |

> **P8 · Los tests se escriben antes de la implementación.**

### Nivel de especificación y costo del error

El nivel de especificación debe acompañar el costo de equivocarse:

| | Vibe coding | Ingeniería asistida | SDD |
|---|---|---|---|
| Definición | Se acepta el código generado sin leerlo en detalle. | Se aplican el flujo base y TDD, y se lee cada diff. | Se redactan especificación, plan y tareas antes de escribir código. |
| Ámbito de uso | Solo prototipos descartables, en una rama aparte. Si el prototipo se conserva, vuelven a regir P7 y P8. | Trabajo cotidiano y prácticas de la materia. | Situaciones de riesgo alto: cambios grandes, duraderos o realizados en equipo. |

![Vibe coding, ingeniería asistida y SDD ordenados según el riesgo, de bajo a alto; a mayor riesgo, más especificación, revisión y verificación](img/etapa4-nivel-de-especificacion.svg)

A medida que aumenta el riesgo, se requiere más especificación, más revisión y más verificación.

> **P9 · Se especifica en proporción al riesgo.**

### Desarrollo guiado por especificación (SDD)

El SDD (*Spec-Driven Development*) organiza el trabajo en cinco fases, cada una con su documento o artefacto:

| # | Fase | Documento | Contenido |
|---|---|---|---|
| 1 | Especificar | `spec.md` | Qué y por qué |
| 2 | Planificar | `plan.md` | Cómo |
| 3 | Dividir | `tasks.md` | Tareas verificables |
| 4 | Implementar | código | Una tarea por vez |
| 5 | Verificar | tests | Contra la especificación |

![Cinco fases de SDD con aprobación humana entre cada una: especificar (spec.md), planificar (plan.md), dividir (tasks.md), implementar (código) y verificar (tests)](img/etapa4-sdd.svg)

Entre cada fase y la siguiente se requiere aprobación humana. GitHub publicó Spec Kit el 02/09/2025, y su versión 1.0.0 apareció el 21/08/2026. En mayo de 2026 se propuso en el repositorio de Spec Kit, con carácter experimental, aplicar SDD solo cuando el alcance o el riesgo lo justifican.

### Automatización y revisión humana en la integración

![Seis etapas desde el commit hasta la integración: commit, hook local, integración continua, revisión de agente, revisión humana e integración; las tres primeras son automáticas y la revisión humana queda a cargo de una persona](img/etapa4-integracion.svg)

Se automatiza todo lo que puede verificarse con un comando: formato, compilación, tests y análisis estático. Queda en manos de las personas lo que requiere criterio, como el diseño, el alcance, la seguridad y la decisión de integrar el cambio.

### Flujo recomendado según el objetivo

| Objetivo | Flujo |
|---|---|
| Programar una funcionalidad | Con riesgo alto, SDD; con riesgo bajo, flujo base con TDD. |
| Depurar | Escribir un test que reproduzca el error, formular una hipótesis y aplicar la corrección mínima. |
| Estudiar un tema | Usar un modo de estudio o un cuaderno con las fuentes de la materia. |
| Preparar un examen | Resolver sin IA; luego comparar resultados y pedir preguntas de práctica. |
| Revisar código | Usar un subagente revisor y luego realizar una revisión humana. |

## Etapa 5 · Calidad y responsabilidad

Conceptos definidos en esta etapa: deuda técnica y sobreingeniería.

### Control de la deuda técnica

La **deuda técnica** es el costo futuro de los atajos y de las decisiones que dificultan modificar el código; su costo principal se paga durante el mantenimiento.

Un agente con contexto limitado tiende a crear funciones nuevas en lugar de reutilizar las existentes. Para prevenirlo, conviene pedirle explícitamente que busque y reutilice el código del proyecto, revisar cada diff en busca de duplicación, reservar tareas específicas de refactorización y medir la deuda con análisis estático en la integración continua.

### Criterios previos a escribir código nuevo

Antes de escribir código nuevo se recorren, en orden, las siguientes preguntas:

1. ¿Es necesario? (principio **YAGNI**)
2. ¿Ya existe en el proyecto?
3. ¿Lo resuelve la biblioteca estándar?
4. ¿Lo resuelve una dependencia ya instalada?
5. ¿Alcanza con una línea?
6. Solo si ninguna de las anteriores lo resuelve, se escribe el código mínimo.

![Escalera de seis escalones descendentes, desde ¿hace falta? (YAGNI) hasta recién entonces, el código mínimo; se detiene en el primer escalón que resuelve el requisito](img/etapa5-escalera.svg)

El recorrido se detiene en el primer escalón que satisface el requisito. Su propósito es evitar la **sobreingeniería**, es decir, la complejidad que la tarea no requiere. La simplificación nunca justifica quitar validaciones, manejo de errores ni medidas de seguridad, y un patrón de diseño solo se justifica ante un problema concreto y presente.

### Responsabilidad sobre el código integrado

La responsabilidad sobre el código recae en quien lo integra:

| Área | Regla |
|---|---|
| Datos y secretos | Los datos personales y el código de terceros solo se procesan en aplicaciones autorizadas (en Argentina rige la Ley 25.326). |
| Permisos del agente | Se otorga el menor permiso necesario y se usan entornos aislados (P6). |
| Transparencia | Se declara el uso de IA ante la cátedra, la empresa o el proyecto. |
| Autoría y calidad | El código generado se revisa y se defiende como propio. |

> **P10 · Ningún dato sensible entra en una aplicación no autorizada.** Las credenciales no entran en ningún prompt.

### Uso de la IA como tutor durante la cursada

| Uso recomendado | Uso a evitar |
|---|---|
| Pedir que explique un análisis o que proponga un caso de prueba. | Presentar la respuesta de la IA como propia. |
| Resolver primero de forma autónoma y comparar después. | Delegar el razonamiento que la práctica busca ejercitar. |

## Etapa 6 · Cuándo apareció cada concepto

![Línea de tiempo de 2017 a 2026: siete conceptos de base entre 2017 y 2024 y dieciocho conceptos nuevos entre 2025 y 2026, con los agregados después de la clase marcados aparte](img/etapa6-linea-de-tiempo.svg)

Las tablas siguientes detallan la fecha y la fuente de cada concepto de la línea de tiempo.

### Conceptos de base (2017-2024)

| Fecha | Concepto | Fuente |
|---|---|---|
| 12/06/2017 | Transformer | Vaswani et al., arXiv 1706.03762 |
| 22/05/2020 | RAG | Lewis et al., arXiv 2005.11401 |
| 28/05/2020 | LLM y prompts (GPT-3) | Brown et al., arXiv 2005.14165 |
| 06/10/2022 | Agentes (ReAct) | Yao et al., arXiv 2210.03629 |
| 30/11/2022 | Chat (ChatGPT) | OpenAI, *Introducing ChatGPT* |
| 13/06/2023 | Uso de herramientas | OpenAI, *Function calling* |
| 25/11/2024 | MCP | Anthropic, *Introducing MCP* |

### Conceptos de 2025 y 2026

Durante 2025 y 2026 apareció un concepto nuevo cada pocos meses:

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
| 10 a 12/11/2026 | Orquestación multimodelo y equipos de agentes en paralelo (Antigravity Orchestrator, `/swarm`) | Google |

Las filas correspondientes a la trifecta letal, Antigravity, la lectura de AGENTS.md por Claude Code, el traspaso de Agent Skills a la AAIF, Copilot Fusion y Antigravity Orchestrator se agregaron después de la clase.

### Ritmo de actualización de las herramientas

Las herramientas de programación con agentes publican versiones con una frecuencia comparable a la de un framework de desarrollo. Entre el 5 y el 16 de octubre de 2026 se publicaron las versiones 2.1.290 a 2.1.302 de Claude Code, y entre el 22/10 y el 03/11, las versiones 2.1.308 a 2.1.318, con un total de 582 entradas de changelog. Codex CLI publica, en promedio, una versión cada cuatro días aproximadamente.

Para mantenerse actualizado conviene consultar los changelogs oficiales de cada herramienta y las especificaciones de MCP, AGENTS.md y Agent Skills, verificar la fecha de cada fuente para priorizar la versión vigente y estudiar los conceptos antes que los comandos, ya que los conceptos son transferibles entre herramientas.

## Etapa 7 · Dos herramientas, una misma tarea

La tarea consiste en agregar a la clase `Playlist`, en el repositorio de la Práctica 2, un orden por duración implementado con el patrón Strategy (`OrdenPorDuracion`), escribiendo primero los tests xUnit.

Para realizarla se necesitan un repositorio git, el SDK de .NET y una rama nueva. La tarea se considera terminada cuando los tests están en verde, el diff fue leído (P7), el código pasó por una revisión libre del sesgo de autor (P5) y el cambio quedó registrado en un commit pequeño.

### Con Claude Code

| Paso | Comando o acción | Resultado | Verificación |
|---|---|---|---|
| 1 | `claude` → `/init` | Borrador de CLAUDE.md | Leerlo y recortarlo a las reglas que el código no expresa |
| 2 | `Shift+Tab` hasta modo plan (o `claude --permission-mode plan`) | Explicación del código actual, sin ediciones | Contrastarla con `Playlist.cs` |
| 3 | «Plan para OrdenPorDuracion como Strategy, tests primero» | Plan con archivos y pasos | Aprobarlo o corregirlo antes de editar |
| 4 | «Escribir los tests xUnit sin implementar» | `PlaylistTests` con casos nuevos | `dotnet test`: en rojo |
| 5 | «Implementar lo mínimo para que pasen» | Clase `OrdenPorDuracion` y su uso en `Playlist` | `dotnet test` en verde y lectura del diff (P7) |
| 6 | Hook `PostToolUse` en `.claude/settings.json` | `dotnet format` y tests tras cada edición | Salida del hook en la sesión |
| 7 | `/code-review` o subagente revisor | Lista de hallazgos | La persona decide sobre cada uno (P5) |
| 8 | `git commit -m "Orden por duración"` | Commit pequeño en la rama | `git log -1` |

### Con Codex

| Paso | Comando o acción | Resultado | Verificación |
|---|---|---|---|
| 1 | `codex` → `/init` | Borrador de AGENTS.md | Leerlo y recortarlo a las reglas que el código no expresa |
| 2 | `codex --sandbox read-only` «Explicar cómo se ordena Playlist» | Explicación del código actual, sin ediciones | Contrastarla con `Playlist.cs` |
| 3 | `/plan` «OrdenPorDuracion como Strategy, tests primero» | Plan con archivos y pasos | Aprobarlo o corregirlo antes de editar |
| 4 | «Escribir los tests xUnit sin implementar» | `PlaylistTests` con casos nuevos | `dotnet test`: en rojo |
| 5 | `codex -s workspace-write -a on-request` «Implementar lo mínimo» | Clase `OrdenPorDuracion` y su uso en `Playlist` | `dotnet test` en verde y lectura del diff (P7) |
| 6 | Hook `PostToolUse` en `.codex/hooks.json` | Formato y tests tras cada edición | Aprobar el hook con `/hooks` y revisar su salida |
| 7 | `codex review --uncommitted` | Lista de hallazgos | La persona decide sobre cada uno (P5) |
| 8 | `git commit -m "Orden por duración"` | Commit pequeño en la rama | `git log -1` |

### Equivalencias entre ambas herramientas

| Concepto | Claude Code | Codex |
|---|---|---|
| Archivo de indicaciones | `CLAUDE.md` (o `AGENTS.md` si no hay) | `AGENTS.md` |
| Solo lectura y plan | modo plan (`Shift+Tab`) | `--sandbox read-only` · `/plan` |
| Skills | `.claude/skills/` | `.agents/skills/` |
| Hooks | `.claude/settings.json` | `.codex/hooks.json` |
| Subagentes | `.claude/agents/*.md` | `.codex/agents/*.toml` |
| Revisión | `/code-review` | `codex review --uncommitted` |

## Etapa 8 · Caso integrador: agenda de consultas de la cátedra

El caso integrador recorre el desarrollo de una aplicación web sencilla, desde la especificación hasta el mantenimiento.

### Alcance

| Actor | Casos de uso |
|---|---|
| Docente | Publicar franja con cupo |
| Estudiante | Reservar franja · Cancelar reserva |
| Sistema | Rechazar si no hay cupo |

La versión 1 incluye franjas, reservas, cancelación y control de cupo. Los avisos por correo y la lista de espera quedan fuera de esta versión y se incorporan más adelante.

### Especificación, plan y tareas

La especificación fija qué se construye antes de decidir cómo construirlo:

| `spec.md`: qué y por qué | `plan.md`: cómo | `tasks.md`: pasos verificables |
|---|---|---|
| HU-02: Como estudiante, reservo una franja con cupo disponible.<br>CA: si el cupo está completo, la reserva se rechaza. | Capas: Dominio, Aplicacion, Web.<br>Stack: ver abajo.<br>Decisión: el cupo se valida en el dominio. | T-01 Franja con cupo<br>T-02 Reservar valida el cupo<br>T-03 Cancelar libera el cupo<br>T-04 Vista de franjas |

La persona aprueba los tres documentos antes de que el agente escriba código (P9).

### Elección del stack

El stack se elige según lo que el equipo está en condiciones de mantener:

| Criterio | Decisión | Motivo |
|---|---|---|
| Lenguaje que el equipo revisa | C# | Es el lenguaje de la materia |
| Aplicación web sencilla, sin SPA | ASP.NET Core con Razor Pages | Vistas generadas en el servidor y poca infraestructura |
| Persistencia sin servidor | SQLite | Un único archivo, sin administración |
| Pruebas | xUnit | Ya se usa en las prácticas |
| Registro de la decisión | `plan.md`, sección Decisiones | La próxima sesión la encuentra |

### Archivo AGENTS.md del caso

El archivo [`ejemplos/agenda-consultas/AGENTS.md`](../ejemplos/agenda-consultas/AGENTS.md) contiene solo las reglas que el código no expresa, y [`CLAUDE.md`](../ejemplos/agenda-consultas/CLAUDE.md) consta de una única línea: `@AGENTS.md`. El archivo no resume el repositorio, porque repetir lo que el código ya dice contradice el alcance de P3.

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

### Implementación de cada tarea con TDD

Cada tarea de `tasks.md` se implementa con un ciclo de TDD. El siguiente test expresa el criterio de aceptación de `spec.md` según el cual una reserva se rechaza si el cupo está completo:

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

El ciclo comienza en rojo, con el test fallando; pasa a verde con el código mínimo en `Franja`; continúa con la lectura del diff (P7); y termina con una refactorización que mantiene los tests en verde.

### Verificación local y en la integración continua

Los hooks verifican cada edición, y la integración continua verifica cada push:

```
Edición del agente → Hook PostToolUse → Commit y push → Integración continua → Revisor y persona
```

| Hooks locales (P4) | | `.github/workflows/ci.yml` |
|---|---|---|
| `PostToolUse` | `dotnet format` · `dotnet test --filter Rapidos` | `on: [push, pull_request]` |
| `PreToolUse` | bloquear `Migrations/*` | `dotnet build` · `dotnet test` · análisis estático sin advertencias nuevas |

La regla que prohíbe modificar migraciones ya aplicadas figura en AGENTS.md como explicación, y el hook se encarga de hacerla cumplir. Los archivos de ejemplo están en [`ejemplos/agenda-consultas/`](../ejemplos/agenda-consultas/).

### Incorporación de MCP y skills

MCP y las skills se incorporan solo cuando un problema concreto lo justifica:

| Necesidad | Alternativa existente | Decisión |
|---|---|---|
| Consultar la base de datos | `sqlite3` desde la terminal | Sin MCP |
| Repetir el alta de una funcionalidad | Seguir `tasks.md` | Skill después de la segunda repetición |
| Gestionar issues | `gh` desde la terminal | MCP de GitHub solo si el equipo lo necesita |
| Documentación de .NET | Documentación oficial | Sin MCP |

Cada incorporación al harness se registra, con su motivo, en `docs/decisiones.md`.

### Subagente revisor

El revisor está definido en [`revisor.md`](../ejemplos/agenda-consultas/.claude/agents/revisor.md) para Claude Code y en [`revisor.toml`](../ejemplos/agenda-consultas/.codex/agents/revisor.toml) para Codex. El revisor no escribió el código que evalúa, y la persona decide sobre cada hallazgo (P5).

### Registro de decisiones

La memoria del proyecto registra cada decisión junto con su motivo:

```markdown
## D-003 · 2026-11-02
Decisión: el cupo se valida en el dominio.
Motivo: la regla se cumple también fuera de la vista web.
Descartada: validar solo en la vista.
```

Una corrección que se repite pasa a `AGENTS.md` (P3), y una decisión de diseño pasa a `decisiones.md`. Toda sesión nueva comienza leyendo ambos archivos.

### Deuda técnica y sobreingeniería en cada revisión

En cada revisión, el revisor verifica que se haya controlado la duplicación en el diff, que ninguna abstracción carezca de un segundo uso y que el análisis estático no reporte advertencias nuevas. Además, cada iteración incluye una tarea de refactorización.

Por ejemplo, si el agente propone una interfaz `IRepositorioFranjas` con una sola implementación, la interfaz se posterga hasta que exista una segunda implementación, conforme al primer escalón (YAGNI).

### Incorporación de una funcionalidad nueva

Una funcionalidad que se agrega meses después también empieza por la especificación:

1. Una sesión nueva lee `decisiones.md` y `AGENTS.md`.
2. Se agrega a `spec.md` la historia HU-07, lista de espera, con sus criterios de aceptación.
3. Se actualizan y aprueban `plan.md` y `tasks.md`.
4. Cada tarea se implementa con TDD, y los tests existentes deben seguir en verde.
5. El revisor y la integración continua no deben reportar advertencias nuevas.
6. Se registra la nueva decisión en `decisiones.md`.

Los tests existentes protegen lo ya construido: si la lista de espera rompiera la regla del cupo, un test fallaría antes de la integración.

### El ciclo completo

Cada cambio recorre el ciclo completo:

```
Especificación → Plan → Tareas → TDD → Hooks → Revisor
      ↑                                            ↓
   Memoria ← Integración ← Revisión humana ← Integración continua
```

## Las diez prácticas (P1-P10)

| | Práctica |
|---|---|
| P1 | Toda salida se verifica. |
| P2 | Si la conversación se degrada, se abre una sesión nueva con un resumen. |
| P3 | Una corrección repetida pasa al archivo de indicaciones (solo lo que el código no expresa). |
| P4 | Una regla crítica se implementa como hook. |
| P5 | Revisa el código alguien que no lo escribió. |
| P6 | Se concede el menor permiso necesario. |
| P7 | Se lee cada diff (el vibe coding se limita a prototipos descartables). |
| P8 | Los tests se escriben antes de la implementación (salvo en prototipos descartables). |
| P9 | La especificación es proporcional al riesgo. |
| P10 | Ningún dato sensible entra en aplicaciones no autorizadas. |

### Síntesis

El modelo predice texto y, por lo tanto, toda salida debe verificarse. La calidad del resultado depende del contexto y del harness en que trabaja el modelo. Por último, quien integra el código debe comprenderlo y es responsable de él.

## Novedades posteriores a la clase (octubre a diciembre de 2026)

La información sobre modelos y herramientas corresponde al 16/12/2026; la de estándares, al 28/11/2026. Los resultados de benchmarks que citan los proveedores son declaraciones propias y no constituyen evaluaciones independientes.

### Modelos lanzados en noviembre y diciembre de 2026

Familias de modelos por proveedor, actualizadas:

| Proveedor | Mayor capacidad | Uso general | Bajo costo y alto volumen |
|---|---|---|---|
| Anthropic | Claude Fable 5.2 (09/11), seguido de Opus 5.5 | Claude Sonnet 5.5 | Claude Haiku 5.5 |
| OpenAI | GPT-6.3 Astra (11/12) | GPT-6.2 Sol (17/11) | GPT-6 Luna |
| Google | Gemini 4 Carbon (10/11) | Gemini 4 Neon (18/11) | Gemini 4 Hydrogen (12/11) |

Detalle de cada modelo:

| Modelo | Fecha | Precio por 1M tokens (entrada / salida, USD) | Contexto | Observaciones |
|---|---|---|---|---|
| Claude Fable 5.2 | 09/11 | 8 / 40 (antes 10 / 50 en 5.1) | 1M | Pertenece al nivel Mythos, superior a Opus. Razona siempre y no admite forzar `tool_choice`. Disponible en Claude Code desde la versión 2.1.321. |
| Claude Mythos 5.2 | 09/11 | 8 / 40 | 1M | Mismo modelo que Fable 5.2, con menos salvaguardas en biología y ciberseguridad; su acceso está restringido a organizaciones verificadas. |
| Gemini 4 Carbon | 10/11 | 4 / 20 (2 / 10 hasta el 30/11) | 1M | Razonamiento profundo, orientado a ingeniería de software y ciberseguridad. |
| Gemini 4 Hydrogen | 12/11 | 1,50 / 7,50 | 1M | Reemplaza la línea "Flash" y ofrece cuatro niveles de razonamiento. |
| Gemini 4 Neon | 18/11 | 3 / 15 | 1M | Uso general; puede orquestar subagentes Hydrogen en paralelo. Es el modelo por defecto de Antigravity desde el 18/11. |
| GPT-6.3 Astra | 11/12 | 8 / 40 | 1,05M | Programación compleja, diseño visual e investigación. Admite audio como entrada. Es el modelo por defecto de Codex CLI desde la versión 0.177.3. |
| GPT-6.2 Astra | 17/11 | 8 / 40 | 1,05M | Versión anterior a GPT-6.3 Astra, con el mismo precio. |
| GPT-6.2 Sol | 17/11 | 2 / 10 | 1,05M | Disponible en Codex. |

En noviembre también se lanzaron Kimi K3.1 Pro (Moonshot, con pesos abiertos), Meta Muse Ember (09/11, modelo pequeño), Qwen4-Max (Alibaba, 16/11), Microsoft MAI Code 2 (17/11, especializado en código) y GLM-5.4 (Z.ai, 23/11).

Retiros y cambios de precio ya vigentes:

- 30/11/2026: se retiró Claude Sonnet 4.5, cuyo reemplazo recomendado es Sonnet 5.5, y se eliminó el *fast mode* de Opus 4.8 en Claude Code.
- 01/12/2026: se duplicaron los precios de Gemini 4 Carbon y Argon al terminar la tarifa de lanzamiento.
- 11/12/2026: fecha de baja en la API de OpenAI de `gpt-5`, `gpt-5-mini`, `gpt-5-nano`, `gpt-5-pro`, `o3` y `o3-pro`.
- 15/12/2026: Google discontinuó Gemini 4 Argon, dos meses después de su lanzamiento (13/10). Las solicitudes de los proyectos existentes se redirigen a Gemini 4 Carbon, con sus tarifas; los proyectos nuevos no pueden usarlo.

Cambios programados:

- 12/01/2027: la escritura en caché de los modelos Gemini 4 pasa a costar 1,25 veces la tarifa base de entrada.
- 22/01/2027: se retira Claude Opus 4.5, cuyo reemplazo recomendado es Opus 5.5.

En un mes cambió la mitad de la tabla de modelos. El criterio de selección, en cambio, se mantuvo: se compara capacidad, costo y volumen, y se elige el modelo según la tarea. En proyectos que deben ser reproducibles, el modelo se fija por nombre y fecha.

### Herramientas de programación

Claude Code (versiones 2.1.308 a 2.1.351, esta última del 16/12):

- Se reforzaron el sandbox y los permisos, con la incorporación de `blockWritesOutsideWorkingDirectories`.
- `ultrathink` ejecuta el turno con esfuerzo xhigh, y la variable `CLAUDE_CODE_SUBAGENT_EFFORT` fija el esfuerzo de los subagentes.
- El modo no interactivo (`claude -p`) devuelve el código de salida 1 ante errores, lo que facilita su uso en integración continua.
- Los hooks del Agent SDK pueden bloquear una acción cuando fallan (`onFailure: "block"`).
- Los servidores MCP pueden solicitar datos al usuario mediante formularios.
- Los comandos que se ejecutan en el sandbox ya no leen por defecto las credenciales guardadas de SSH y de servicios en la nube (2.1.341, 09/12).
- Las reglas de permiso como `Bash(rm *)` dejaron de cubrir esos comandos cuando los ejecuta `xargs`, y en macOS, Linux y WSL se rechaza el borrado con `rm` de la carpeta personal o del disco completo (2.1.347, 14/12).
- El límite predeterminado de subagentes simultáneos por sesión pasó de 20 a 64, o a 32 en equipos con 4 GB de memoria o menos (2.1.349, 16/12).

Codex (versiones 0.166 a 0.178):

- En el DevDay 2026 (29/09) se presentaron una CLI renovada, entornos reutilizables en la nube (Codex Cloud) y revisiones de código automáticas.
- Las versiones 0.168 y 0.169 (13/11) incorporaron paneles de conversación lateral, un centro de control de agentes y la configuración de proveedores de modelos desde la terminal.
- La versión 0.175 (09/12) permite ejecutar tareas en la nube desde scripts con `codex exec --cloud`.
- La versión 0.177.3 (11/12) adoptó GPT-6.3 Astra como modelo por defecto.

Google Antigravity:

- Orchestrator (12/11) alterna automáticamente entre Gemini 4 Carbon, para la planificación, y Hydrogen, para la ejecución, dentro de una misma tarea, con el fin de reducir costo y tiempo. Desde el 18/11 existe una variante que planifica con Gemini 4 Neon.
- El comando `/swarm` coordina equipos de agentes en paralelo sobre varios *worktrees* para tareas de ingeniería de gran tamaño.

GitHub Copilot (anuncios de GitHub Universe, 28/10/2026, y novedades de diciembre):

- Copilot Fusion elige qué modelo, o qué combinación de modelos, resuelve cada paso de una tarea según lo que ese paso requiere: razonamiento, generación, depuración o uso de herramientas.
- Copilot Projects permite ejecutar sesiones de agentes en paralelo sobre varios repositorios, con continuidad entre la aplicación, VS Code, la terminal y la web.
- Con Agent Plugins 1.0 (agosto de 2026), un plugin construido una vez funciona en varias herramientas compatibles.
- Según el informe Octoverse 2026, en septiembre más del 40 % de los pull requests comenzó con un borrador generado por un agente, frente al 17 % de marzo.
- Desde el 15/12, las sesiones en la nube admiten *computer use*: Copilot ejecuta y prueba aplicaciones de escritorio y web, y comparte capturas y videos del resultado.
- Agent Merge en la nube (15/12) puede resolver por sí solo comentarios de revisión y alertas de análisis de código en un pull request. Su uso no reemplaza la lectura del diff (P7).

### Estándares

| Estándar | Novedad |
|---|---|
| Agent Skills | Anthropic lo donó a la AAIF el 22/10/2026. El formato `SKILL.md` no cambia (solo `name` y `description` son obligatorios); cambia la gobernanza, que ahora incluye versiones, propuestas formales y una guía de seguridad. |
| AAIF | Pasa a administrar diez proyectos: A2A, Agent Router, agentgateway, AGENTS.md, goose y MCP, a los que se suman Agent Skills, Open Responses (OpenAI), OpenEnv (Hugging Face) y OpenSandbox (Alibaba). |
| MCP 2026-07-28 | Núcleo sin estado (petición y respuesta), solicitudes con varias idas y vueltas, enrutamiento por encabezados, listas cacheables, autorización reforzada (con validación obligatoria del parámetro `iss`) y un marco formal de extensiones. Las versiones anteriores tienen un plazo de 12 meses para dejar de usarse. |
| AGENTS.md | Lo usan más de 60.000 repositorios. Claude Code lo lee desde la versión 2.1.277 cuando no hay CLAUDE.md. |
| Spec Kit | Versión 1.x estable (1.0.11, publicada el 24/09/2026), con integraciones para más de 30 agentes. |

## Conceptos complementarios

Esta sección reúne conceptos que no se trataron en la clase o que surgieron después de ella.

### 1. Esfuerzo de razonamiento

Los modelos actuales generan tokens de razonamiento internos antes de responder. El **nivel de esfuerzo** (*effort*: `low`, `medium`, `high`, `xhigh` o `max`) regula la cantidad de razonamiento.

Un esfuerzo mayor mejora los resultados en tareas difíciles, pero aumenta el costo y la latencia, ya que los tokens de razonamiento se facturan como tokens de salida. Por eso el esfuerzo, al igual que el modelo, se elige según la tarea: una búsqueda simple no requiere el nivel `xhigh`. En los subagentes conviene fijarlo de forma explícita; por ejemplo, un esfuerzo alto para el revisor y uno bajo para el buscador.

### 2. Enrutamiento y orquestación multimodelo

En lugar de usar un único modelo para toda la tarea, el harness asigna un modelo a cada paso: uno costoso para planificar y revisar, y otro económico y rápido para los pasos mecánicos. Copilot Fusion, Antigravity Orchestrator y los subagentes configurados con otro modelo aplican este enfoque.

En términos de la materia, se trata de una aplicación del patrón Strategy a nivel de sistema, porque la estrategia de resolución cambia según el paso, y de un ejemplo de la relación entre costo y calidad como criterio de diseño.

### 3. Equipos de agentes en paralelo y worktrees

En este esquema, varios agentes trabajan simultáneamente, cada uno en su propio **git worktree** (una copia de trabajo aislada, de la misma rama o de ramas distintas), y un orquestador integra los resultados. El esquema conviene cuando las tareas son independientes.

Sin embargo, el estudio *CooperBench* (2026) observó tasas de éxito aproximadamente un 30 % menores cuando los agentes colaboran en una tarea que cuando la resuelven por separado. La coordinación entre agentes sigue siendo un problema abierto, y aumentar la cantidad de agentes no mejora el resultado de forma automática.

### 4. Agentes asíncronos en la nube

En esta modalidad, el agente se ejecuta en un entorno remoto, sin que la computadora del desarrollador esté encendida, y entrega un pull request para revisión. Codex Cloud, el agente de programación de Copilot y las sesiones en la nube de Claude Code funcionan de este modo.

El flujo base no cambia: el pull request se revisa como cualquier otro (P5, P7), y el entorno remoto debe contar solo con los secretos y permisos necesarios (P6, P10).

### 5. Seguridad: inyección de prompts y trifecta letal

La **inyección de prompts** ocurre cuando un contenido no confiable, como un issue, una página web, un archivo o la respuesta de un servidor MCP, incluye instrucciones que el modelo termina siguiendo. Como el modelo recibe instrucciones y datos por el mismo canal, no existe una separación garantizada entre ambos. OWASP ubica esta vulnerabilidad en el primer lugar de su clasificación para aplicaciones con LLM.

Simon Willison (2025) denominó **trifecta letal** a la combinación de tres capacidades que vuelve explotable a un agente para el robo de datos:

1. acceso a datos privados;
2. exposición a contenido no confiable;
3. capacidad de comunicarse hacia el exterior (red, correo o issues públicos).

Un agente de programación casi siempre cumple la primera condición, de modo que la defensa consiste en eliminar la segunda o la tercera:

| Medida | Práctica relacionada |
|---|---|
| Sandbox y red restringida por defecto | P6 |
| Hooks `PreToolUse` que bloquean comandos y destinos | P4 |
| Instalar solo skills, plugins y servidores MCP de origen conocido, y leer lo que ejecutan | P6, P10 |
| No incluir credenciales en el contexto | P10 |
| Revisión humana de todo cambio que proviene de un agente | P5, P7 |

Las skills, los plugins y los servidores MCP son código y texto que el agente ejecuta u obedece. Por lo tanto, forman parte de la cadena de suministro del proyecto y se tratan como dependencias: deben tener origen conocido, versión fijada y revisión.

### 6. Protocolos entre agentes: A2A y MCP

MCP conecta a un agente con herramientas y datos. **A2A** (*Agent2Agent*), administrado actualmente por la AAIF, conecta a un agente con otro agente: permite descubrir capacidades, delegar tareas e intercambiar resultados.

### 7. Plugins y marketplaces

Un **plugin** empaqueta varias piezas del harness (skills, hooks, subagentes, servidores MCP y comandos) para instalarlas en conjunto. Los plugins facilitan compartir la configuración de un equipo, pero también amplían la superficie de riesgo, ya que un plugin puede incluir hooks que se ejecutan automáticamente.

### 8. Evaluación de agentes

Los modelos y agentes se comparan mediante benchmarks como SWE-bench, Terminal-Bench, MCP Atlas, Agent Arena o los índices de Artificial Analysis. Al interpretar sus resultados conviene considerar quién realizó la medición, dado que las cifras de los anuncios provienen del propio proveedor; si el benchmark mide la tarea de interés (un benchmark de terminal no informa sobre el desempeño en C# con xUnit); y cuánto costó alcanzar el resultado en tokens, tiempo y nivel de esfuerzo. Para un equipo, la evaluación más pertinente surge de ejecutar sus propios tests sobre sus propias tareas.

## Glosario

| Término | Definición |
|---|---|
| A2A | Protocolo abierto para la comunicación entre agentes. |
| AAIF | Agentic AI Foundation (Linux Foundation). Administra MCP, AGENTS.md, Agent Skills, A2A y otros estándares. |
| Agente | Modelo que trabaja en un ciclo con herramientas hasta cumplir un objetivo. |
| AGENTS.md | Formato abierto de archivo de indicaciones del proyecto para agentes de programación. |
| Alucinación | Respuesta falsa con apariencia correcta. |
| CLAUDE.md | Archivo de indicaciones del proyecto para Claude Code. |
| Corpus | Conjunto de documentos propios que se usa en RAG. |
| Deuda técnica | Costo futuro de los atajos y de las decisiones que dificultan modificar el código. |
| Diff | Diferencias entre la versión anterior y la nueva del código. |
| Embedding | Vector numérico que representa el significado de un fragmento de texto. |
| Esfuerzo (effort) | Cantidad de razonamiento que realiza un modelo antes de responder; incide en la calidad, el costo y la latencia. |
| Fecha de corte | Último momento cubierto por los datos de entrenamiento. |
| Harness | Conjunto de elementos que rodean al modelo en un agente y determinan qué ve, qué puede hacer y qué se verifica. |
| Hook | Script que se ejecuta ante un evento del ciclo del agente. |
| Ingeniería de contexto | Decisión sobre qué información entra al contexto y cuál queda afuera. |
| Inyección de prompts | Instrucciones maliciosas ocultas en contenido que el agente lee. |
| LLM | Modelo de lenguaje de gran tamaño, que genera texto prediciendo el siguiente token. |
| MCP | Model Context Protocol: protocolo abierto para conectar agentes con herramientas y datos. |
| Memoria del proyecto | Archivos que conservan decisiones y convenciones entre sesiones. |
| Plugin | Paquete que agrupa skills, hooks, subagentes y servidores MCP. |
| Programación agéntica | Delegación de tareas completas a un agente, con supervisión humana. |
| Prompt | Pedido que se formula al modelo en cada turno. |
| RAG | Generación aumentada por recuperación: el modelo consulta un corpus antes de responder. |
| Sandbox | Entorno que limita lo que el agente puede leer, escribir o ejecutar. |
| SDD | Desarrollo guiado por especificación: especificación, plan, tareas y, por último, código. |
| Skill | Procedimiento empaquetado que el agente carga cuando lo necesita. |
| Sobreingeniería | Complejidad que la tarea no requiere. |
| Subagente | Agente con contexto propio que devuelve un resultado acotado a un orquestador. |
| TDD | Desarrollo guiado por tests, con el ciclo rojo, verde y refactor. |
| Temperatura | Grado de aleatoriedad en la elección del próximo token. |
| Token | Unidad en la que se divide el texto para su procesamiento por el modelo. |
| Transformer | Arquitectura de red neuronal basada en el mecanismo de atención (2017). |
| Trifecta letal | Combinación de acceso a datos privados, exposición a contenido no confiable y comunicación externa, que vuelve explotable a un agente. |
| Ventana de contexto | Conjunto de información que el modelo recibe en una interacción, medido en tokens. |
| Vibe coding | Aceptación de código generado sin leerlo en detalle; se limita a prototipos descartables. |
| Worktree | Copia de trabajo adicional de un repositorio git, que permite a varios agentes trabajar en paralelo sin interferir entre sí. |
| YAGNI | *You Aren't Gonna Need It*: principio según el cual no se construye lo que todavía no es necesario. |

## Fuentes

### Fuentes de la clase

Modelos (2026): TechNews, Claude Opus 5.5 (23/09/2026); INSIDE, Claude Sonnet 5.5 (29/09/2026); Changelog de Claude Code 2.1.293, Haiku 5.5 (07/10/2026); Presenc AI, línea de modelos Gemini (01/10/2026); TechNews, GPT-6 Sol y Luna (23/09/2026); Codex CLI 0.161.0, GPT-6.1 Sol por defecto (07/10/2026).

Herramientas (2026): documentación oficial de Claude Code (memoria, AGENTS.md e importaciones; modos de permiso; skills; hooks); documentación oficial de Codex (comandos, AGENTS.md, hooks, subagentes).

Estándares: OpenAI, Agentic AI Foundation y AGENTS.md (09/12/2025); especificación MCP 2026-07-28; Agent Skills, estándar abierto (18/12/2025); GitHub Spec Kit, historia y versión 1.0.0; Spec Kit PR 2699, SDD selectivo (26/05/2026); [agents.md](https://agents.md).

Estudios y recursos para la cursada: Gloaguen et al., *Evaluating AGENTS.md*, arXiv 2602.11988v2 (23/06/2026); Böckeler, *Harness engineering*, martinfowler.com (02/04/2026); Osmani, *Agent Harness Engineering* (19/04/2026); *Harness Engineering*, arXiv 2609.00006; Google Workspace Updates, NotebookLM en Classroom (27/04/2026); Glasp, comparación de modos de estudio (2026); Fowler, *Technical Debt* y *Yagni*; Ley 25.326 de Protección de los Datos Personales.

Historia: Vaswani et al., *Attention Is All You Need* (2017); Lewis et al., *Retrieval-Augmented Generation* (2020); Brown et al., *Language Models are Few-Shot Learners* (2020); Yao et al., *ReAct* (2022); OpenAI, *Introducing ChatGPT* (30/11/2022); OpenAI, *Function calling* (13/06/2023); Anthropic, *Introducing the Model Context Protocol* (25/11/2024); Karpathy en X, vibe coding (02/02/2025); Willison, *Context engineering* (27/06/2025); GitHub Blog, *Spec-driven development* (02/09/2025); Anthropic, *Introducing Agent Skills* (16/10/2025).

### Fuentes agregadas en la actualización de noviembre de 2026

- Changelog oficial de Claude Code. <https://code.claude.com/docs/en/changelog>
- Claude World, *What's New in Claude Code: November 2026 (v2.1.308–2.1.318)*. <https://claude-world.com/articles/claude-code-november-2026-whats-new/>
- Simon Willison, AGENTS.md en Claude Code 2.1.277 (18/09/2026). <https://simonwillison.net/2026/Sep/18/thariq-shihipar/>
- TecAdmin, *November 2026 AI Model Releases*. <https://tecadmin.net/november-2026-ai-model-releases/>
- LLM Gateway, línea de tiempo de modelos. <https://llmgateway.io/timeline>
- Google Antigravity, *Gemini 4 Hydrogen and Orchestrator*. <https://antigravity.google/blog/gemini-4-hydrogen-in-google-antigravity>
- The New Stack, Gemini 4 y Orchestrator (12/11/2026). <https://thenewstack.io/?p=22843541>
- The Next Web, Copilot Fusion y Octoverse 2026. <https://thenextweb.com/news/github-universe-copilot-fusion-octoverse-agents>
- InfoWorld, Copilot multiagente y CooperBench. <https://www.infoworld.com/article/4242710/github-bets-on-multi-agent-software-development-with-copilot-overhaul.html>
- Havoptic, Codex CLI, noviembre de 2026. <https://www.havoptic.com/releases/openai-codex/2026/11>
- Anthropic, *Donating Agent Skills to the Agentic AI Foundation* (22/10/2026). <https://www.anthropic.com/news/donating-agent-skills-to-the-agentic-ai-foundation>
- AAIF, *Agent Skills: Sharing Team Expertise Across AI Agents*. <https://aaif.io/blog/agent-skills-sharing-team-expertise-across-ai-agents>
- Developers Digest, *Agent Skills Moves to the AAIF*. <https://www.developersdigest.tech/blog/agent-skills-agentic-ai-foundation-what-changes-2026>
- Blog de MCP. <https://blog.modelcontextprotocol.io/>
- Anthropic, *Bringing MCP 2026-07-28 to Claude*. <https://claude.com/blog/bringing-mcp-2026-07-28-to-claude>
- GitHub Spec Kit. <https://github.github.com/spec-kit/>
- Maloyan y Namiot, *Prompt Injection Attacks on Agentic Coding Assistants*, arXiv 2601.17548. <https://arxiv.org/abs/2601.17548>
- Help Net Security, OWASP y la inyección de prompts en producción (06/2026). <https://helpnetsecurity.com/2026/06/11/owasp-prompt-injection-ai-security-failures>
- Software Mansion, *Agentic Engineering: Security* (trifecta letal). <https://agentic-engineering.swmansion.com/becoming-productive/security/>

### Fuentes agregadas en la actualización de diciembre de 2026

Consultadas el 16/12/2026:

- Anthropic, *Model deprecations*. <https://platform.claude.com/docs/en/about-claude/model-deprecations>
- Claude Code, documentación de *fast mode*. <https://code.claude.com/docs/en/fast-mode>
- OpenAI, *Deprecations*. <https://developers.openai.com/api/docs/deprecations>
- OpenAI, ficha de GPT-6.3 Astra. <https://developers.openai.com/api/docs/models/gpt-6.3-astra>
- OpenAI, versiones publicadas de Codex. <https://github.com/openai/codex/releases>
- Google, changelog de la API de Gemini. <https://ai.google.dev/gemini-api/docs/changelog>
- Google, precios de la API de Gemini. <https://ai.google.dev/gemini-api/docs/pricing>
- Google Antigravity, changelog. <https://antigravity.google/changelog>
- GitHub, *computer use* de Copilot en la nube (15/12/2026). <https://github.blog/changelog/2026-12-15-github-copilot-computer-use-available-on-linux-and-in-the-cloud-select-an-option/>
- GitHub, Agent Merge en la nube (15/12/2026). <https://github.blog/changelog/2026-12-15-agent-merge-in-the-cloud-adds-review-fixes-and-easier-rollout-at-scale/>

## Cómo citar este documento

Formato APA (7.ª edición):

Gómez, M. (2026). *IA generativa y programación agéntica (2026)* [Material de consulta, Complejidad Temporal y Patrones de Diseño, Ingeniería en Informática, Universidad Nacional Arturo Jauretche]. Recuperado el 16 de diciembre de 2026, de https://github.com/maurogmz/ia-programacion-asistida/blob/main/docs/01-ia-generativa-y-programacion-agentica.md

Como el documento se actualiza periódicamente, al citarlo conviene indicar la fecha de consulta y la fecha de última actualización que figura en el [README](../README.md).
