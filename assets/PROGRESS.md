# PROGRESS.md — Registro de traspaso entre agentes

> En modo paralelo, cada agente escribe en `handoff/tasks/T-XX.md`; el integrador
> consolida aquí al fusionar o cerrar la tarea.

> Entradas nuevas SIEMPRE al inicio. Cada agente escribe una al terminar o pausar.
> Un agente que retoma el proyecto solo necesita leer las últimas 2-3 entradas.
> Cuando supere ~50 entradas, las antiguas se mueven a `PROGRESS.archive.md`.

---

## PLANTILLA (copiar hacia arriba)

## AAAA-MM-DD — T-XX (estado: completa | incompleta) — [agente/modelo]

- **Hecho:** qué se implementó, en qué archivos
- **Pendiente:** qué falta exactamente para cerrar la tarea (ser específico)
- **Decisiones:** elecciones de diseño tomadas y por qué
- **Gotchas:** trampas, configuraciones raras, cosas que le ahorrarán tiempo al siguiente
- **Verificación:** qué se corrió y su resultado (tests ✓/✗, lint ✓/✗, build ✓/✗)
- **Último commit:** hash + mensaje

---

## Ejemplo

## 2026-07-19 — T-09 (incompleta) — Claude Code / Sonnet

- **Hecho:** cliente API de pasarela en `src/lib/payments.ts`, tipos en `src/types/payment.ts`
- **Pendiente:** webhook handler en `/api/webhooks/payment` + test de idempotencia
- **Decisiones:** idempotency keys en vez de dedup por ID de orden (ver payments.ts:45)
- **Gotchas:** el sandbox de la pasarela solo envía webhooks a URLs públicas → usar ngrok en local
- **Verificación:** lint ✓, tests ✓ (los existentes), build ✓
- **Último commit:** a1b2c3d `wip: T-09 falta webhook handler`
