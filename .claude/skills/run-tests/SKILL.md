---
name: run-tests
description: Ejecutar la suite RSpec de Vaibmi dentro de Docker. Usar siempre que haya que correr tests, comprobar que la suite está en verde, ejecutar un spec concreto o buscar qué spec cubre un criterio de aceptación.
---

# Ejecutar tests en Vaibmi

Los tests corren **dentro del contenedor**. No intentes ejecutar `rspec` en la máquina: las gemas y la base de datos viven en Docker.

```bash
# Suite completa
docker compose run --rm web bundle exec rspec

# Un archivo
docker compose run --rm web bundle exec rspec spec/system/admin_access_spec.rb

# Un ejemplo concreto (línea)
docker compose run --rm web bundle exec rspec spec/models/post_spec.rb:42
```

## Qué spec cubre un criterio

Los specs de sistema citan el criterio de `docs/especificacion.md` en su descripción:

```bash
grep -rn "F2-C4" spec/
```

Si un criterio no aparece, no está cubierto.

## Gotchas

- Si la base de test no existe o le faltan migraciones: `docker compose run --rm web bin/rails db:test:prepare`.
- WebMock bloquea toda la red: un spec que llama a YouTube o LinkedIn sin fake ni cassette falla a propósito.
- Las cassettes de VCR se leen antes de commitearlas: no pueden llevar tokens.
- Los specs de `VideoRenderer` usan ffmpeg real con clips diminutos; el resto, `FakeVideoRenderer`.
- TDD obligatorio (ver `docs/testing.md`): spec en rojo primero, por la razón esperada.
