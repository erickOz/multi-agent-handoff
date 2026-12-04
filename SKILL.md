---
name: multi-agent-handoff
description: >-
  Coordina varios agentes de IA (Claude Code, OpenCode, Antigravity, Cursor,
  etc.), posiblemente de modelos distintos, para trabajar sobre un mismo
  proyecto de forma que cualquiera pueda retomar donde otro quedó. Úsalo
  SIEMPRE que el usuario: empiece o cierre una sesión de trabajo en un proyecto
  que use este sistema; pida "continuar donde quedó otro agente", "retomar la
  tarea", "Retomemos el proyecto" (disparador literal de inicio), "Cerremos
  el chat" (disparador literal de cierre), "cerrar/pausar la sesión",
  "documenta todo lo que hicimos", "traspaso" o "handoff"; avise de que la
  ventana de tokens o la cuota se está agotando ("me quedan pocos tokens",
  "guarda el estado", "que te releve otro agente"); quiera aplicar,
  instalar o adoptar este flujo en un proyecto nuevo o ya avanzado; o mencione
  AGENTS.md, PLAN.md o PROGRESS.md. Actívalo aunque el usuario no nombre el
  sistema por su nombre, siempre que el contexto sea trabajo continuado y
  verificable en un repositorio con relevo entre agentes.

# Metadatos para que Hermes la auto-descubra. Fuente única: el repo en
# ~/.claude/skills/multi-agent-handoff; sync.sh copia a Codex y Hermes.
metadata:
  hermes:
    tags: [handoff, multi-agent, coordination, project-context, workflow]
    related_skills: [plan, spike, test-driven-development, requesting-code-review]
---

# Multi-agent handoff

Sistema para que agentes de IA distintos (y de modelos distintos) trabajen sobre
un mismo proyecto turnándose sin perder el hilo. Funciona en cualquier
herramienta que lea `AGENTS.md` (Claude Code, OpenCode, Antigravity, Gemini CLI,
Cursor…).

## Principio único del que sale todo lo demás

**El estado del proyecto vive en archivos del repositorio, nunca en la memoria
de un agente.** La memoria de sesión se pierde al cerrar, difiere entre modelos
y no se puede auditar. Un archivo commiteado, sí. Por eso cada agente se orienta
leyendo archivos al empezar y deja su rastro en archivos al terminar. Si algo
importa y no está en un archivo o en un commit, para el sistema no existe.

Tres archivos centrales sostienen esto en cada proyecto:

- **`AGENTS.md`** (en la raíz) — las reglas de trabajo (doctrina). Pequeño y curado; se lee siempre. Vive en la raíz porque las herramientas lo auto-descubren ahí; no se mueve.
- **`handoff/PLAN.md`** — las tareas y su estado. La fuente de verdad de qué falta.
- **`handoff/PROGRESS.md`** — el diario consolidado. En solitario lo actualiza el
  agente; en paralelo lo consolida el integrador.

Cuando hay trabajo paralelo se añade **`handoff/tasks/T-XX.md`**, un manifiesto
por tarea con dueño, rama, commit base, archivos propios, dependencias y
verificación. En paralelo, los agentes actualizan su manifiesto; el integrador
es quien consolida `PLAN.md` y `PROGRESS.md`. Esto evita convertir los dos
archivos centrales en un conflicto de merge permanente.

La doctrina (`AGENTS.md`) está en la raíz; el estado volátil se agrupa en
`handoff/` para no mezclarse con los archivos propios del proyecto (código,
requirements, etc.). Los agentes llegan a `handoff/` porque `AGENTS.md` les
dice dónde está.

Git es el cuarto pilar: los commits son los checkpoints reales. El código nunca
miente; un `handoff/PROGRESS.md` desactualizado sí.

## Estados de una tarea en handoff/PLAN.md

`[ ]` pendiente · `[~]` en progreso (funciona como lock: solo un agente a la vez)
· `[x]` terminada y verificada · `[!]` bloqueada. Una tarea solo llega a `[x]`
con su verificación registrada (ver escalera abajo).

## El ciclo de cada sesión de trabajo

Cuando el usuario esté trabajando en un proyecto que ya tiene el sistema
instalado, seguir este bucle. Es lo que reemplaza los "prompts de copiar-pegar".

### Al ABRIR una sesión («Retomemos el proyecto»)

0. **Comprobar si hay otra sesión abierta** en esta carpeta: leer
   `handoff/SESION-ABIERTA.md` (ver «Aviso de sesión abierta»). Si existe y no
   es de esta misma sesión, **detenerse antes de leer o tocar nada más** y
   preguntar al usuario. Si no existe, crearlo.
1. Leer `handoff/PLAN.md`, `handoff/PROGRESS.md` (últimas 2-3 entradas) y la sección
   "Aprendizajes acumulados" de `AGENTS.md`.
2. Ejecutar `git log --oneline -10` y `git status` para ver el estado real.
3. **Verificar cada pendiente antes de mencionarlo** (ver abajo). Un `[ ]` en
   `PLAN.md` es una pista, no un hecho: puede haberse resuelto en otro chat,
   por el usuario a mano, o quedar a medias en una nota de otra tarea.
4. Identificar la tarea: la que esté `[~]` (que otro dejó a medias) o la primera
   `[ ]` **ya verificada** de la fase actual.
5. Si es una tarea nueva y no hay paralelismo, marcarla `[~]` en
   `handoff/PLAN.md` ANTES de empezar (el lock).
6. Si hay o habrá paralelismo, **no asignar un id desde una copia local**. Seguir
   la reserva atómica de «Modo paralelo»: el coordinador publica primero el id,
   la propiedad y las dependencias; recién entonces nace la rama/worktree.
7. **Proponer el plan al usuario y esperar su confirmación antes de implementar.**
   Corregir un plan cuesta segundos; corregir código mal encaminado cuesta horas.

Si la tarea la dejó otro agente a medias: leer su última entrada en `handoff/PROGRESS.md`
y el diff del último commit. Confirmar qué está hecho, qué falta y qué decisiones
ya se tomaron — **no revertirlas**. Luego continuar.

#### Aviso de sesión abierta (`handoff/SESION-ABIERTA.md`)

El lock `[~]` dice qué **tarea** está tomada, pero viaja por git y no dice si
ahora mismo hay un agente dentro de la carpeta. Dos agentes abiertos sobre el
mismo árbol (dos ventanas, dos herramientas) se pisan sin que ninguno haya
hecho commit. Este archivo lo evita: es local, **no se versiona** y lo puede
leer cualquier herramienta o tablero.

- **Al abrir:** si no existe, crearlo con este contenido y asegurarse de que
  git lo ignora (añadir `handoff/SESION-ABIERTA.md` a `.git/info/exclude` si
  el `.gitignore` del proyecto no lo tiene; así no hace falta ningún commit):

  ```markdown
  # Sesión abierta
  - Agente: herramienta / modelo
  - Tarea: T-XX título corto (o «orientándose» si aún no hay tarea)
  - Ahora: qué estás haciendo en este momento, en una frase llana
  - Zona: carpetas o archivos que vas a tocar (o «todo el repositorio»)
  - Desde: AAAA-MM-DD HH:MM
  - Equipo: nombre del equipo
  - Ya cambiados al abrir: archivos que `git status` ya mostraba (o «ninguno»)
  ```

  «Ya cambiados al abrir» es la **foto de entrada**: lo que estaba sin
  confirmar antes de que este agente tocara nada. Sirve para distinguir, más
  tarde, lo propio de lo ajeno.

- **Si ya existe y es de otro:** no leer más, no editar, no instalar
  dependencias, no arrancar servidores. Decir al usuario quién figura, en qué
  tarea, en qué zona y desde cuándo, y esperar su decisión. Si el usuario
  autoriza entrar porque las zonas no se tocan, añadir un bloque propio al
  mismo archivo (las mismas líneas, empezando por «- Agente:», tras una línea
  en blanco) y, al cerrar, borrar solo ese bloque. Nunca se entra a la zona
  de otro, y lo que es de todos (`PLAN.md`, `PROGRESS.md`, dependencias,
  configuración) solo lo toca uno: el que entró primero. Si tiene más de 12 horas,
  decirlo: lo más probable es que alguien cerró sin borrarlo, pero lo decide
  el usuario, no el agente.
- **Mientras se trabaja:** reescribir la línea «Ahora» cada vez que cambia el
  paso (no en cada orden): «leyendo los términos de búsqueda de noviembre»,
  «corriendo las pruebas», «esperando tu respuesta sobre el título». La lee el
  usuario en un tablero para saber qué hace cada agente sin preguntarle, así
  que va en lenguaje llano, sin rutas ni nombres de función. Reescribirla
  también sirve de señal de vida: un aviso que lleva mucho sin cambiar se
  toma por un agente parado.
- **Cuando no puedes seguir sin el usuario** (falta una decisión, un permiso,
  un dato, una aprobación): la línea «Ahora» empieza por «esperando tu» o
  «necesito que» y dice qué falta en concreto: «esperando tu decisión sobre
  la foto de portada», «necesito que apruebes la lista de negativas». El
  tablero reconoce ese arranque, marca el puesto como «te necesita» y avisa
  al usuario; con otra redacción el agente parece seguir trabajando y nadie
  viene. En cuanto el usuario responde, se reescribe con el paso siguiente.
- **Al cambiar de tarea:** actualizar la línea «Tarea».
- **Al cerrar o pausar:** borrarlo, siempre, también en el cierre por cuota.
- **Trabajo de solo lectura** (analizar, auditar, revisar): no crea el
  archivo, pero sí lo lee, y avisa al usuario si hay alguien dentro. Solo
  lectura es literal: no se edita, no se instalan dependencias, no se
  arrancan servidores ni se generan archivos dentro del repositorio. Si el
  análisis descubre algo que arreglar, se anota y se propone; para arreglarlo
  hay que abrir sesión como cualquier otra tarea.

#### Archivos que cambian sin que los hayas tocado

Señal de que hay otro agente (o el usuario) trabajando en la misma carpeta,
aunque no haya dejado aviso. Se comprueba **antes de cada commit** y cada vez
que `git status` muestre algo inesperado: comparar con la foto de entrada y
con lo que esta sesión editó.

Si aparece un archivo cambiado que no es tuyo:

1. **Parar** de editar.
2. **No revertirlo** (ni `checkout`, ni `restore`, ni `stash`): es trabajo de
   alguien.
3. **No incluirlo en tu commit.**
4. **Decírselo al usuario**: qué archivo, a qué hora cambió y qué estabas
   haciendo tú. Él decide quién sigue.

Lo mismo vale para lo que ya estaba cambiado al abrir: no es tuyo, no se
confirma ni se limpia sin preguntar.

**Commits solo con archivos propios.** Se añaden uno por uno los archivos que
esta sesión editó (`git add ruta`). Nada de `git add -A`, `git add .` ni
`git commit -a`: así es como un agente se lleva, sin querer, el trabajo de
otro en su commit.
- **Límite:** solo protege dentro de un mismo equipo. Entre equipos distintos
  la protección sigue siendo el `[~]` publicado en git.

En modo paralelo cada worktree tiene su propia carpeta y por tanto su propio
aviso; el reparto entre worktrees lo sigue dando el manifiesto de cada tarea.

#### Verificar los pendientes (obligatorio antes de listarlos)

Decirle al usuario que algo está pendiente cuando ya se hizo es engañarlo. Por
cada pendiente que se vaya a mencionar:

1. **Buscarlo en todo `PLAN.md`** por id, nombre, número o importe, no solo en su
   línea: otra tarea puede decir «HECHO» o tener una nota más reciente.
2. **Buscarlo en `PROGRESS.md`** (entradas posteriores a la nota) y en
   `git log --all --grep` con su id o nombre.
3. **Comprobar la fuente viva** que diga si ocurrió: el código (¿existe la
   función, la pantalla, el test?), la base de datos, el servicio desplegado,
   la rama remota. Lo que el documento dice que «falta» se busca en la fuente
   real antes de repetirlo.
4. **Si resulta hecho**: marcarlo `[x]` con fecha y evidencia en ese momento,
   commitearlo y no presentarlo como pendiente.

El informe de apertura separa tres grupos, cada pendiente con una línea de cómo
se comprobó:

- **Pendientes confirmados** (y de quién dependen: del agente o del usuario).
- **Cerrados ahora** porque ya estaban hechos (se corrigió el plan).
- **Sin comprobar** (si no hubo tiempo o falta acceso): se dicen así, nunca como
  pendientes.

La memoria del agente, un manifiesto antiguo o la lista de otro chat **no son
fuente**: caducan.

### Al CERRAR un chat («Cerremos el chat»)

Disparador literal: **«Cerremos el chat»** (también «cierra la sesión»,
«cerremos la sesión», «documenta todo y cierra»). El usuario no tiene que
pedir cada paso: esta frase los incluye todos. Es el par de «Retomemos el
proyecto»: lo que no se deja bien cerrado aquí reaparece como falso pendiente
en el chat siguiente.

1. **Inventario del chat.** Recorrer la conversación entera, incluido el resumen
   si hubo compactación, y listar:
   - lo que se hizo: commits en **todos** los repos tocados, despliegues,
     escrituras en bases de datos o servicios externos;
   - lo que hizo **el usuario por su cuenta** y contó en el chat (registró un
     pago, desinstaló algo, habló con alguien);
   - las decisiones y correcciones del usuario;
   - lo que se pidió y no se terminó.
2. **Contrastar con `PLAN.md`.** Cada ítem hecho → `[x]` con fecha y evidencia
   (commit, orden, verificación). Buscar además **todas las menciones** del
   mismo asunto en el plan (`grep` por id, nombre, número): las notas de otras
   tareas que aún lo dan por pendiente se corrigen también. Lo que quedó a medias
   → `[~]` o `[ ]` con una nota exacta de qué falta. Pendientes nuevos y reales →
   se añaden. Decisiones del tipo «dejarlo así por ahora» se escriben como
   decisión, no como pendiente.
3. **`PROGRESS.md`**: una entrada por tarea o bloque, con el formato de abajo.
   En paralelo: el manifiesto de cada tarea y la consolidación del integrador.
4. **`AGENTS.md`**: si el usuario corrigió algo que podría repetirse, o repitió
   una instrucción que ya había dado, se convierte en regla (con fecha y de
   dónde salió). Comprobar que no contradice reglas existentes.
5. **Resto de la documentación afectada**: README, índices de fuentes, runbooks,
   manifiestos.
6. **Memoria del agente** (si la herramienta tiene): actualizar o borrar las
   notas de estado que el chat dejó viejas («pendiente», «falta», «lo hace él»).
7. **Git**: nada sin commit en ningún repo tocado; push; worktrees y ramas
   locales/remotas ya fusionadas, eliminadas (ver «Integración»).
7b. **Borrar `handoff/SESION-ABIERTA.md`** en cada repo donde esta sesión lo
   creó.
8. **Informe final**, corto:
   - Hecho y marcado (qué se cerró en esta sesión).
   - Pendientes reales que quedan, verificados, y de quién dependen.
   - Lo que no se pudo cerrar y por qué (un permiso, un dato del usuario).

Escribir la entrada de `handoff/PROGRESS.md` pensando en que **otro agente de otro modelo
la leerá sin ningún contexto previo**. Ese es el criterio de calidad.

Para una **pausa a mitad de tarea** el mínimo es: borrar `handoff/SESION-ABIERTA.md`, commit `wip: T-XX lo que falta`,
`PROGRESS.md` y `PLAN.md` al día (en paralelo, solo el manifiesto) y `[x]` solo
con verificación registrada; si no, `[~]`/`active`.

### Cierre preventivo por cuota (relevo de emergencia)

El relevo más común es por agotamiento: la ventana de tokens o la cuota se acaba
a mitad de tarea. La regla es **cerrar antes de quedarse sin margen**: un cierre
limpio a tiempo vale más que media tarea extra.

- **Disparadores:** el usuario avisa ("me quedan pocos tokens", "guarda el
  estado", "que te releve otro agente") o el agente nota que la sesión acumula
  mucho contexto y la tarea no cerrará en esta sesión.
- **Acción:** dejar de escribir código y ejecutar el protocolo de cierre:
  commit `wip:` y, según el modo, actualizar los archivos centrales o el
  manifiesto de la tarea.
- En ese cierre, "Pendiente" y "Decisiones" se escriben con especial cuidado:
  el siguiente agente retomará sin ningún otro contexto.
- Nunca estirar la sesión "hasta que aguante": si muere sin una entrada central
  o un manifiesto actualizado, el trabajo queda invisible para el sistema.

### Formato de entrada en handoff/PROGRESS.md

```markdown
## AAAA-MM-DD — T-XX (completa | incompleta) — [herramienta/modelo]
- Hecho: qué se implementó y en qué archivos
- Pendiente: qué falta EXACTAMENTE para cerrar (específico y accionable)
- Decisiones: elecciones tomadas y por qué (para que nadie las revierta)
- Gotchas: trampas, configs raras, cosas que le ahorran tiempo al siguiente
- Verificación: qué se corrió/probó y su resultado
- Último commit: hash + mensaje
```

### Mantener handoff/PROGRESS.md ligero (rotación)

`handoff/PROGRESS.md` crece sin límite y todo agente lo abre al iniciar sesión: un
archivo enorme encarece cada relevo. Cuando supere las ~50 entradas (o 2-3
meses), mover las antiguas a `handoff/PROGRESS.archive.md` y dejar en el activo solo
las últimas ~10. La entrada más reciente nunca se mueve.

## Escalera de verificación (definición de "terminado")

Verificar NO significa "los tests pasan". Significa **demostrar, de una forma que
el siguiente agente pueda confiar y reproducir, que la tarea quedó hecha y no
rompió lo que ya funcionaba.** Los tests son solo la forma más barata de esa
evidencia, no la única. Muchos proyectos válidos (landings, sitios, scripts) no
tienen tooling de tests, y el sistema debe funcionar igual.

Cada tarea se verifica en el **escalón más alto que el proyecto permita hoy**. Si
no existe, se usa el inmediato inferior. Nunca se salta la verificación.

- **E3 · Tests automatizados** — la suite en verde. El ideal.
- **E2 · Chequeos estáticos** — typecheck / lint / que el build compile sin errores.
- **E1 · Smoke manual** (mínimo por defecto si no hay tooling) — la app levanta,
  se ejercita a mano el flujo afectado y se registran en `handoff/PROGRESS.md` los pasos
  exactos y el resultado, de modo que otro pueda reproducirlos.
- **E0 · Revisión** (solo tareas de contenido/config sin lógica) — leer el diff;
  justificar en `handoff/PROGRESS.md` por qué no aplica ejecutar.

Regla de oro: una tarea pasa a `[x]` solo con su verificación registrada de forma
reproducible en `handoff/PROGRESS.md`. "Funciona en mi máquina" sin pasos escritos no cuenta.

Montar tooling que falte (subir de escalón) es una mejora que va al Backlog como
tarea normal; **nunca es requisito para empezar a usar el sistema.**

## Reglas de trabajo que todo agente debe respetar

- Una tarea a la vez. No avanzar a la siguiente sin cerrar la actual.
- Tareas atómicas: si una no cabe en una sesión, dividirla en `handoff/PLAN.md` primero.
- No refactorizar fuera del alcance de la tarea sin registrarlo en `handoff/PROGRESS.md`.
- Bug ajeno encontrado de paso: NO arreglarlo; agregarlo al Backlog de `handoff/PLAN.md`.
- Ante ambigüedad de diseño: elegir lo más simple y documentarlo en `handoff/PROGRESS.md`.
- No mezclar modelos a mitad de una decisión de diseño abierta: que la cierre
  quien la empezó, o reiniciarla desde el plan.
- Commits solo con archivos propios, añadidos uno por uno; un archivo que
  cambió sin que lo tocaras no se revierte ni se confirma: se avisa al usuario.
- Una tarea de solo lectura no edita, no instala y no arranca nada.

## Modo paralelo: aislar el código, compartir el estado

El handoff funciona con un árbol cuando los agentes se relevan. Desde que dos
agentes editarán código simultáneamente se activa **modo paralelo** y rigen estas
invariantes:

- nadie trabaja directamente en `main`;
- una tarea = una rama + un worktree + un manifiesto;
- un coordinador reserva ids, propiedad y dependencias;
- un integrador designado fusiona una tarea a la vez y, como parte inseparable
  de esa integración, actualiza toda la documentación pertinente;
- ninguna rama o worktree permanece abierto si ya no contiene commits por
  integrar a `main`.

### 1. Detectar y declarar el modo

Revisar locks, manifiestos activos, commits recientes, worktrees y
`git status --short`. Si el usuario anuncia otro agente, existe una tarea ajena
activa o aparecen cambios no propios, asumir paralelismo. Un cambio solo externo
(hosting, Meta, correo) puede operar con manifiesto sin worktree, pero conserva
dueño y lock.

### 2. Reserva atómica antes de crear la rama

El falso lock que hay que evitar es escoger `T-XX` desde una copia local de
`PLAN.md`: dos agentes pueden elegir el mismo número y enterarse al final.

El coordinador hace la reserva en el árbol de integración:

1. `git fetch origin` y actualizar `main` por fast-forward.
2. Comprobar ids y propiedades ya publicados en `handoff/tasks/` y `PLAN.md`.
3. Elegir id y crear `handoff/tasks/T-XX.md` desde `assets/TASK.md`, con:
   objetivo, dueño, rama, commit base, archivos/módulos propios, dependencias,
   estado y línea base de CI.
4. Marcar `[~]` en `PLAN.md`, commit de coordinación y push **antes** de crear
   el worktree.
5. Si el push es rechazado, no forzarlo: actualizar, volver a comprobar y
   elegir otro id si hubo colisión.
6. Solo después crear `agent/T-XX-descripcion` desde el commit publicado.

Una reserva no autoriza archivos de otra tarea. Si dos manifiestos se solapan,
el coordinador cambia el reparto, declara una dependencia o los vuelve
secuenciales antes de que alguien escriba código.

### 3. Trabajar sin pelear por el diario

Cada agente modifica únicamente su código y `handoff/tasks/T-XX.md`. No edita
`PLAN.md` ni `PROGRESS.md` durante el desarrollo paralelo. Registra en su
manifiesto decisiones, gotchas, commits, verificación y cualquier ampliación de
propiedad aprobada.

Las dependencias son explícitas (`depends_on`). Una tarea dependiente no se
integra antes que su dependencia. Si `main` recibe un hotfix, el coordinador lo
integra primero y señala qué tareas deben actualizar su base; nadie esconde el
hotfix dentro de una rama funcional no relacionada.

### 4. Gate previo al PR

Antes de abrir o actualizar un PR:

1. Detener servidores, watchers y recursos temporales del worktree.
2. `git fetch origin`; comparar la rama con `origin/main` y revisar cambios en
   archivos propios, dependencias y conflictos.
3. Incorporar `origin/main` solo cuando sea necesario para resolver conflictos,
   satisfacer dependencias o cumplir la política del repositorio.
4. Leer los workflows de CI (`.github/workflows/` u equivalente) y ejecutar
   localmente todos los gates reproducibles, no solo el atajo habitual. Tests,
   typecheck, lint, build y E2E son gates distintos si CI los trata así.
5. Comparar con la línea base registrada: si `main` ya estaba rojo, declararlo;
   no atribuir la deuda a la rama ni fusionar a ciegas. El coordinador crea una
   tarea de reparación o decide el bloqueo.
6. Actualizar el manifiesto con resultados exactos y abrir el PR.

### 5. Integración

El integrador revisa propiedad, dependencias, diff y CI; fusiona una tarea por
vez sin forzar protecciones. Si un conflicto toca lógica de otro dueño, vuelve
al agente responsable. Si es solo consolidación de handoff, conserva ambos
manifiestos y actualiza los documentos centrales.

Quien incorpora commits o un PR a `main` es también responsable de dejar el
estado documental completo en esa misma integración: `PLAN.md`, `PROGRESS.md`,
el manifiesto de la tarea y cualquier README, ADR, runbook o referencia que el
cambio vuelva obsoleta. La documentación no queda como una tarea implícita para
otro agente. El integrador puede ser cualquier agente designado; el rol no está
ligado a una herramienta o modelo.

Al terminar:

1. Fusionar con CI verde.
2. Consolidar `PLAN.md` y `PROGRESS.md` desde `handoff/tasks/T-XX.md`.
3. Marcar la tarea integrada y registrar commit/PR; incluir en el mismo cierre
   toda documentación afectada.
4. Comparar la rama con `main`. Si no tiene commits únicos por integrar y el
   worktree está limpio, eliminar el worktree y después la rama local/remota.
   Si hay cambios sin commit o commits únicos, no borrar: documentar dueño y
   siguiente acción.
5. Auditar las demás ramas de la tanda y cerrar con el mismo criterio cualquiera
   que ya no tenga trabajo pendiente. No dejar ramas vacías, totalmente
   fusionadas u obsoletas abiertas «por si acaso».

La protección técnica recomendada completa la convención: bloquear pushes
directos a `main`, exigir PR y checks, e impedir merge con CI pendiente o rojo.

## Instalar el sistema en un proyecto

Cuando el usuario quiera adoptar esto en un proyecto (nuevo o avanzado), leer
`references/setup.md` y seguir la ruta que corresponda. Resumen:

- **Proyecto nuevo:** instalar plantillas → descomponer el objetivo en tareas
  atómicas en `handoff/PLAN.md` → que el usuario apruebe el plan → arrancar el bucle.
- **Proyecto avanzado:** instalar plantillas → hacer arqueología del código (solo
  lectura) → reconstruir `handoff/PLAN.md` con lo ya hecho marcado `[x]` → entrada cero
  en `handoff/PROGRESS.md` → arrancar el bucle.

Las plantillas listas para copiar están en `assets/`: `AGENTS.md` va a la raíz;
`PLAN.md`, `PROGRESS.md` y una copia de `TASK.md` como `TASK.template.md` van en
`handoff/`, junto a `handoff/tasks/`. En Claude Code, crear además `CLAUDE.md`
con la línea `Lee y sigue AGENTS.md.` para que apunte al archivo común.

## Hacer evolucionar el sistema

El aprendizaje fluye de lo efímero a lo permanente: `handoff/PROGRESS.md` (registro) →
"Aprendizajes acumulados" de `AGENTS.md` (doctrina del proyecto) → plantilla base
(doctrina transversal). Cuando un gotcha aparece 2-3 veces, se promueve a regla.
La disciplina está en podar: la sección de aprendizajes debe caber en una
pantalla. Para las retrospectivas y la promoción entre proyectos, leer
`references/evolucion.md`.

## Editar o mejorar esta skill

Cuando el usuario pida cambiar la skill misma (no el sistema dentro de un
proyecto), leer `MAINTAINING.md`: dice dónde está la fuente, qué copias hay y
los pasos (editar, commit, sincronizar, push). Repositorio público:
https://github.com/erickOz/multi-agent-handoff

## Referencias

- `references/setup.md` — instalación paso a paso para proyecto nuevo y avanzado.
- `references/evolucion.md` — retrospectivas y promoción de aprendizajes.
- `references/manual-rapido.md` — manual de bolsillo: rutas A/B resumidas, uso
  diario, errores comunes. Ideal para compartir con humanos o releer rápido.
- `assets/AGENTS.md`, `assets/PLAN.md`, `assets/PROGRESS.md`, `assets/TASK.md` — plantillas.
