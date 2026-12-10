#!/bin/sh
# Tras cada build de Docker, limpia lo que ese build deja atrás.
#
# Con Docker Desktop y el almacén containerd:
#
#   - Imágenes anteriores: con containerd, reconstruir una etiqueta borra la
#     anterior en el acto. `image prune` (solo las colgadas) se llama igual
#     porque cuesta poco y cubre el almacén clásico.
#   - Caché de build: esto sí se acumula. `builder prune -f` SIN `-a` se lleva
#     solo la caché huérfana y deja la compartida, así que el siguiente build
#     sigue siendo rápido.
#
# Lo que NO se hace, a propósito:
#   - `builder prune -a`: el siguiente build iría desde cero.
#   - `image prune -a` o `system prune -a`: se llevarían las imágenes de OTROS
#     proyectos que comparten daemon.
#
# Recibe el JSON del hook por stdin. No hay `jq` en este shell, así que se mira
# el texto crudo: basta con saber si la orden llevaba un build.
set -eu

entrada="$(cat)"

case "$entrada" in
  *"docker compose build"*|*"docker-compose build"*|*"docker build"*|*"--build"*) ;;
  *) exit 0 ;;
esac

imagenes="$(docker image prune -f 2>/dev/null | grep -i reclaimed | sed 's/.*: //' || true)"
cache="$(docker builder prune -f 2>/dev/null | grep -i '^Total:' | sed 's/.*Total:[[:space:]]*//' || true)"

if [ "${imagenes:-0B}" != "0B" ] || { [ -n "${cache:-}" ] && [ "${cache}" != "0B" ]; }; then
  printf '{"systemMessage":"Limpieza tras el build — imágenes: %s, caché de build: %s.","suppressOutput":true}\n' \
    "${imagenes:-0B}" "${cache:-0B}"
else
  printf '{"suppressOutput":true}\n'
fi
