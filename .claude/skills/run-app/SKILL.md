---
name: run-app
description: Arrancar Vaibmi en local (docker compose) y verificar cambios en la app real - levantar servicios, entrar al panel, ver logs de web y jobs, comprobar renders y subidas. Usar cuando haya que comprobar una funcionalidad en el navegador o diagnosticar el entorno de desarrollo.
---

# Arrancar y verificar Vaibmi en local

Todo corre en docker compose: `web` (Rails, puerto 3000), `jobs` (Solid Queue), `css` (Tailwind por polling) y `db` (PostgreSQL).

```bash
docker compose up -d
curl -s -o /dev/null -w "%{http_code}" http://localhost:3000/up   # → 200
```

URLs:

- Panel: http://localhost:3000/admin (pide sesión; cuenta del autor en `docs/operations.md`)
- Blog público: http://localhost:3000/blog

## Diagnóstico

```bash
docker compose logs -f web     # Rails
docker compose logs -f jobs    # publicación programada, render, subidas, métricas
docker compose logs -f css     # si los estilos no se actualizan
docker compose run --rm web bin/rails console
```

## Gotchas

- No compilar Tailwind a mano: el contenedor `css` ya recompila (ver `docs/operations.md`).
- Tras cambiar el Gemfile: `docker compose run --rm web bundle install` y reiniciar `web` y `jobs`.
- Render, subida y purga ocurren en `jobs`, no en `web`: si «no pasa nada» tras pulsar Renderizar, mirar los logs de `jobs`.
- La grabación (`getDisplayMedia`) necesita un contexto seguro: `localhost` vale; una IP de la red local no.
- Nunca subir a YouTube contra el canal real en desarrollo: sin auditoría, el vídeo queda privado para siempre (ver `docs/canales.md`).
- Verificar el comportamiento de verdad, no solo que el controlador responde.
