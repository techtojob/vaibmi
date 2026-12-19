---
name: run-app
description: >-
  Arrancar Vaibmi en local (docker compose) y verificar cambios en la app real:
  levantar servicios, comprobar /up, entrar al panel, ver logs de web/jobs/css y
  diagnosticar el entorno de desarrollo. Usar cuando haya que comprobar una
  funcionalidad en la app o diagnosticar Docker en local.
---

# Arrancar y verificar Vaibmi en local

Todo corre en docker compose: `web` (Rails, puerto 3000), `jobs` (Solid Queue), `css` (Tailwind por polling) y `db` (PostgreSQL).

```sh
docker compose up -d
curl -s -o /dev/null -w "%{http_code}" http://localhost:3000/up   # → 200
```

URLs:

- Panel: `http://localhost:3000/admin` (pide sesión; cuenta del autor en `docs/operations.md`)
- Blog público: `http://localhost:3000/blog`

## Diagnóstico

```sh
docker compose logs --tail 100 web
docker compose logs --tail 100 jobs   # publicación programada, render, subidas, métricas
docker compose logs --tail 100 css    # si los estilos no se actualizan
docker compose run --rm web bin/rails console
```

Para comprobar que Solid Queue está vivo (su log suele salir vacío):

```sh
docker compose exec db psql -U postgres -d vaibmi_development_queue -c "select kind, last_heartbeat_at from solid_queue_processes;"
```

## Gotchas

- No compilar Tailwind a mano: el contenedor `css` (`bin/tailwindcss-poll`) recompila solo.
- Tras cambiar el `Gemfile`: `docker compose run --rm web bundle install` y reiniciar `web` y `jobs`.
- Render, subida y purga ocurren en `jobs`, no en `web`: si «no pasa nada» tras pulsar Renderizar, revisar los logs de `jobs`.
- La grabación (`getDisplayMedia`) necesita contexto seguro: `localhost` vale; una IP de red local no.
- Nunca subir a YouTube contra el canal real en desarrollo (ver `docs/canales.md`).
- Verificar el comportamiento real, no solo que el controlador devuelve 200.
