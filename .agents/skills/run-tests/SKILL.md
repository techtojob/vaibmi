---
name: run-tests
description: >-
  Ejecutar la suite RSpec de Vaibmi dentro de Docker y comprobar cobertura de
  criterios de aceptación. Usar siempre que haya que correr tests, comprobar
  que la suite está en verde, ejecutar un spec concreto o localizar qué spec
  cubre un criterio de docs/especificacion.md.
---

# Ejecutar tests en Vaibmi

Los tests corren **dentro del contenedor**. No ejecutar `rspec` en el host: Ruby, gemas y PostgreSQL viven en Docker.

```sh
# Suite completa
docker compose run --rm web bundle exec rspec

# Un archivo
docker compose run --rm web bundle exec rspec spec/system/admin_access_spec.rb

# Un ejemplo concreto (línea)
docker compose run --rm web bundle exec rspec spec/models/post_spec.rb:42
```

## Qué spec cubre un criterio

Los specs de sistema citan el id del criterio de `docs/especificacion.md` en su descripción:

```sh
git grep -n "F2-C4" spec/
```

Si un criterio no aparece, no está cubierto.

## Gotchas

- Si la base de test no existe o faltan migraciones: `docker compose run --rm web bin/rails db:test:prepare`.
- WebMock bloquea toda la red salvo `localhost`: una llamada externa sin fake ni cassette falla a propósito.
- Revisar siempre las cassettes de VCR antes de commitear: no pueden contener tokens ni secretos.
- Los specs de `VideoRenderer` usan ffmpeg real con clips diminutos; el resto usan `FakeVideoRenderer`.
- TDD obligatorio (ver `docs/testing.md`): spec en rojo primero, por la razón esperada.
