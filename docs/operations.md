# Operaciones

Todo corre en Docker. **No hay Ruby ni Node en la máquina**, así que cualquier `rails`, `bundle` o `rspec` va dentro de un contenedor.

Este documento cubre el día a día en desarrollo. El despliegue con Kamal se escribe cuando exista, no antes: documentar un despliegue que todavía no existe es inventar.

---

## Primera vez

```bash
docker compose build
docker compose run --rm web bundle install
docker compose run --rm web bin/rails db:prepare
docker compose up
```

**Dos Dockerfiles.** `Dockerfile.dev` es la imagen de desarrollo que usa `compose.yaml`; `Dockerfile` es el de producción que genera Rails y usa Kamal. No se mezclan.

**La imagen no lleva las gemas.** Viven en el volumen `bundle`, montado en `/usr/local/bundle`. Por eso el `bundle install` de la primera vez no sobra, y es el mismo que hay que repetir cada vez que se añade una gema. No hace falta reconstruir la imagen por una gema.

**El `.env` es opcional.** Para arrancar no hace falta: la base de datos la configura `compose.yaml`. Se copia de `.env.example` cuando haya credenciales de Google o LinkedIn que poner.

`db:prepare` crea tres bases: `vaibmi_development`, `vaibmi_development_queue` (Solid Queue, como en producción) y `vaibmi_test`.

La primera vez, `db:prepare` carga también las semillas.

- App: http://localhost:3000
- Panel: http://localhost:3000/admin

Los cuatro servicios: `web` (Rails), `jobs` (Solid Queue), `css` (Tailwind por polling) y `db` (PostgreSQL 17).

Para comprobar que Solid Queue está vivo (su log sale vacío en `docker compose logs jobs`, y es normal):

```bash
docker compose exec db psql -U postgres -d vaibmi_development_queue -c "select kind, last_heartbeat_at from solid_queue_processes;"
```

---

## Si ya lo tenías levantado

Tras traer cambios con gemas, migraciones o semillas nuevas:

```bash
docker compose run --rm web bundle install
docker compose run --rm web bin/rails db:prepare
docker compose run --rm web bin/rails db:seed
docker compose up -d
docker compose restart web jobs
```

---

## Día a día

```bash
docker compose up -d                          # levantar
docker compose down                           # parar (los volúmenes sobreviven)
docker compose logs -f web                    # logs de Rails
docker compose logs -f jobs                   # jobs: publicación, render, subidas
docker compose run --rm web bin/rails console
```

**Refresco automático del navegador:** en desarrollo `Dev::LiveReload` (`lib/dev/live_reload.rb`) hace polling cada 1,5 s sobre `app/`, `config/routes.rb`, `config/locales/` y `app/assets/builds/tailwind.css`. Si solo cambia el CSS actualiza la hoja de estilos sin recargar la página; si cambia código o vistas recarga la pestaña. Para desactivarlo en local: `LIVE_RELOAD=0` en `.env` y reiniciar `web`. Si editas código que corre en Solid Queue sigue haciendo falta `docker compose restart jobs`.

---

## Con qué se entra en desarrollo

| Correo | Contraseña | Rol |
|---|---|---|
| `autor@vaibmi.test` | `vaibmi-desarrollo` | `admin` |

La crea `db/seeds.rb`, **solo en desarrollo**. Que la contraseña esté escrita en el repo solo es seguro mientras la guarda `Rails.env.development?` siga ahí. Sembrar otra vez no pisa una contraseña que hayas cambiado.

En desarrollo no sale ningún correo; quedan escritos en `log/development.log`. Ahí el enlace de una invitación sale partido en varias líneas. Para tenerlo entero:

```bash
docker compose exec web bin/rails runner 'puts "http://localhost:3000/invitation/edit?token=" + User.find_by!(email: ARGV[0]).generate_token_for(:invitation)' correo@ejemplo.com
```

---

## Calidad

```bash
docker compose run --rm web bin/rubocop -a
docker compose run --rm web bin/brakeman
```

---

**`tailwindcss:watch` no funciona a través del bind mount en Windows.** El watch de Tailwind 4 depende de eventos nativos del sistema de ficheros, y en Docker Desktop sobre Windows no llegan: el watcher se queda ciego y además se sale solo en modo detached (el contenedor muere con código 0 y parece que «no pasa nada»). Se resuelve con `bin/tailwindcss-poll`, que compara mtimes cada dos segundos y llama al binario de Tailwind directamente, no a la tarea de Rake, que arranca Rails entero para nada (unos 10 s frente a 1 s por compilación).

**Añadir una gema no basta con editar el Gemfile.** Hay que correr `docker compose run --rm web bundle install` para que entre en el volumen, y reconstruir la imagen si se quiere horneada.

**Nada de logs creciendo sin freno.** Cada servicio lleva `logging: json-file` con `max-size: 10m` y `max-file: 3`: sin eso Docker no rota nada y los logs crecen dentro del disco virtual. Y en Rails, `config.log_file_size` bajo en desarrollo y test (el valor de fábrica de Rails 8 son 100 MB).

**Los vídeos llenan el disco.** Los clips y los renders viven en `storage/` hasta que YouTube los procesa. Si una purga falla en silencio, se acumulan gigas. Antes de pelearse con un Docker que no arranca, mirar el disco: el daemon se cae si se llena C: y el síntoma no lo dice.

**Memoria: el equipo de desarrollo va justo.** Con 8 GB de RAM, Docker Desktop tiene asignados unos 5 GB y Windows se queda casi sin margen. Al construir una imagen con muchos paquetes, la máquina virtual de Docker crece hasta que Windows la mata: el build falla con `failed to receive status: ... EOF`, y luego el daemon devuelve `500 Internal Server Error` a todo durante un rato, mientras se reinicia. Pasó tres veces seguidas el 2026-12-10 con ffmpeg y Chromium en la imagen. Qué hacer:

- Antes de un build grande, cerrar lo que no se use (Discord, ventanas de VS Code que sobren).
- Si el daemon da 500, esperar un par de minutos: se recupera solo cuando termina de reiniciar la VM.
- Lanzar los builds largos con el log a un archivo, para no perder el progreso.
- Arreglo de verdad: más RAM (el portátil tiene una ranura libre) o un archivo de paginación más grande en un disco con espacio, para subir el límite de memoria de Windows.

**El navegador y ffmpeg pesan, y entran cuando hacen falta.** No están en la imagen todavía. Chromium (para Cuprite) entra con el primer spec de sistema que necesite JavaScript; ffmpeg, con `VideoRenderer` en la Fase 4. Mientras tanto, los specs de sistema van con el driver `rack_test` de Capybara, que no necesita navegador.

**El disco virtual de Docker crece pero no encoge solo** (en este equipo está en `D:\Docker\wsl\disk\docker_data.vhdx`; por defecto, en `%LOCALAPPDATA%\Docker\wsl\disk\`). Purgar libera espacio dentro del archivo, pero Windows no lo ve hasta que se compacta. El orden importa:

1. **Purgar**: `docker builder prune -a`, `docker image prune`, `docker container prune`.
2. **TRIM dentro de la VM**, con Docker en marcha: `wsl -d docker-desktop -e sh -c "fstrim -av"`. Sin esto, compactar recupera mucho menos.
3. **Parar** Docker Desktop y `wsl --shutdown`.
4. **Compactar**, como administrador:
   ```
   diskpart
     select vdisk file="C:\Users\<tu>\AppData\Local\Docker\wsl\disk\docker_data.vhdx"
     attach vdisk readonly
     compact vdisk
     detach vdisk
   ```
   No borra nada: recorta el archivo hasta lo que realmente contiene.

**Nunca `docker system prune -a`**: se lleva las imágenes de los otros proyectos que comparten daemon.

**Tras cada build se limpia solo.** El hook de `.claude/settings.json` llama a `.claude/hooks/limpia-builds-docker.sh` después de cualquier orden con `build`: `image prune` (solo colgadas) y `builder prune -f` sin `-a` (solo la caché huérfana; el siguiente build sigue siendo rápido).
