---
name: verify-task
description: >-
  Validar una tarea terminada o preparar un PR en Vaibmi: ejecutar RSpec,
  RuboCop, Brakeman, bundler-audit e importmap audit en Docker, y revisar el
  checklist de calidad, documentación y criterios de aceptación. Usar antes de
  dar por cerrada cualquier tarea o abrir una PR.
---

# Validar tarea y preparar PR en Vaibmi

Ejecutar en Docker la suite completa y todas las comprobaciones que corre `.github/workflows/ci.yml`:

```sh
docker compose run --rm web bundle exec rspec
docker compose run --rm web bin/rubocop
docker compose run --rm web bin/brakeman --no-pager
docker compose run --rm web bin/bundler-audit
docker compose run --rm web bin/importmap audit
```

## Checklist antes de cerrar

1. **Criterios de aceptación:** comprobar con `git grep -n "F?-C?" spec/` que cada criterio tocado tiene spec de sistema.
2. **Especificación y progreso:** si cambió comportamiento, `docs/especificacion.md` se actualizó primero; `docs/PLAN.md` refleja el estado real.
3. **Patrones:** si entró algún patrón nuevo, está registrado en `docs/patterns.md` en el mismo cambio.
4. **Calidad (REGLA 2):** revisar `git diff` buscando los olores de `docs/code-quality.md` (sin callbacks con efectos secundarios, sin N+1, sin secretos ni `.env` ni tokens en cassettes).
5. **Coherencia (REGLA 2):** contrastar lo dicho/planificado con lo realmente implementado y verificado.
