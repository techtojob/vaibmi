# REGLA 1
NO SEAS UN PELOTA

# REGLA 2

Antes de empezar un desarrollo, ten en cuenta `docs/code-quality.md` y, tras revisar lo que hay, valora si toca refactorizar.

Coherencia entre lo que se ha dicho y lo que se ha hecho: al acabar, compara las dos cosas.


## Proyecto

Vaibmi (por Vmvwebworks, `vaibmi.com`) es un **devlog con estudio de vídeo integrado**. Se escribe la entrada, se graba la pantalla, se monta el vídeo, se sube a YouTube, se difunde en LinkedIn y se mide qué canal trae impacto. Es **un solo blog** con acceso al panel **por invitación**; el público solo lee.

El contenido atómico es el **Post**: Markdown con su introducción, que puede llevar un **Video** montado a partir de **Clips** (grabados en el navegador, subidos o imágenes) con **Effects** encima (texto, zoom, desenfoque). Un post publicado se difunde en canales (**Distribution**), y cada difusión acumula fotos diarias de sus métricas (**MetricSnapshot**).

### El recorrido

1. **Escribir.** Borrador en Markdown con previsualización y resaltado de código.
2. **Grabar.** Pantalla y micro desde el navegador, en uno o varios clips.
3. **Montar.** Recortar, dividir, unir e insertar clips; textos, zoom y desenfoque. Renderizar a MP4 con ffmpeg.
4. **Subir.** El MP4 va a YouTube como privado en cuanto está renderizado. Cuando YouTube lo procesa, se borran los ficheros.
5. **Programar.** El post se programa en el calendario mensual, o se publica a mano.
6. **Publicar y difundir.** A su hora, el post se publica, el vídeo pasa a público y sale en LinkedIn con su introducción y su enlace.
7. **Medir.** Visitas al blog por origen, métricas de YouTube y de LinkedIn, por post y en total.

### Reglas del dominio

- **Un solo blog, acceso por invitación.** No hay registro público: el admin invita y quita invitados desde `/admin`, y los invitados generan contenido. Leer el blog no necesita cuenta.
- **La hora la decide el blog.** El vídeo se sube a YouTube como privado en cuanto está renderizado, y pasa a público cuando se publica el post. Nunca antes.
- **Un post con vídeo no se publica si su vídeo no tiene `youtube_id`.** Se queda programado y el calendario lo marca con un aviso.
- **Una `Distribution` con `external_id` nunca se vuelve a publicar.** Todo reintento es idempotente: publicar dos veces en LinkedIn es el fallo que más se ve y el que no se puede deshacer.
- **El vídeo vive en disco solo hasta que YouTube lo procesa.** Después solo queda el `youtube_id`. Se purga tras la confirmación de procesado, nunca tras la mera subida.
- **No se publica en un canal con la conexión caducada o a menos de 7 días de caducar.** Se avisa en el panel y se pide reconectar.
- **La previsualización es aproximada; el render de ffmpeg es la verdad.** El CSS sobre el `<video>` orienta, pero lo que cuenta es el MP4.
- **El desenfoque es una medida de privacidad**, no un adorno: si una zona marcada no sale desenfocada en el render, se ha filtrado un dato.
- **Zona horaria: `Europe/Madrid`.**

**Entidades principales:** `User` (quien entra al panel), `Post`, `Video`, `Clip`, `Effect` (STI: `TextEffect`, `ZoomEffect`, `BlurEffect`), `Distribution`, `Connection`, `MetricSnapshot`, y las tablas de Ahoy (`Ahoy::Visit`, `Ahoy::Event`).

**Especificación y criterios de aceptación:** `docs/especificacion.md`. Es la fuente de verdad del comportamiento.

**Estado y roadmap:** `docs/PLAN.md` (pendiente y hecho con checks; se actualiza al completar cada tarea).

---

## Stack técnico

Ruby 4.0 · Rails 8.1 + PostgreSQL + Solid Queue (sin Redis) + Hotwire (Turbo + Stimulus) + importmap + Tailwind + ERB. Markdown con `commonmarker`. Vídeo con ffmpeg en la imagen y Active Storage en disco local. Acceso con Devise por invitación, sin registro público, y permisos con Pundit; cuentas conectadas con OmniAuth (Google y LinkedIn). Analítica con Ahoy sin cookies. Deploy con Kamal 2 a un VPS.

Ver `docs/stack.md` para versiones, gemas y variables de entorno.

---

## Sub-agentes y delegación

Antes de empezar a escribir código, ver `docs/code-quality.md`.

### Cuándo dividir una tarea

Dividir si la tarea toca **más de un dominio** Y el cambio en cada dominio es lo bastante grande para justificarlo.
**No dividir** en: hotfixes, cambios de configuración, refactors pequeños dentro de un solo archivo.

### Tipos de sub-agentes

**Backend Agent**: modelos, controllers, transiciones de estado, jobs, Markdown

**Data Agent**: migraciones, índices, constraints, JSONB, rendimiento

**Testing Agent**: RSpec, Capybara + Cuprite, factories, fakes, VCR, ciclo TDD

**Frontend Agent**: ERB, Turbo Frames, Stimulus, Tailwind, calendario, grabación (`MediaRecorder`) y editor

**Video Agent**: `VideoRenderer`, ffmpeg, `TimeRange`, efectos y su previsualización

**Channels Agent**: OAuth, `Youtube::Client`, `Linkedin::Client`, `Channels::*`, métricas

### Protocolo de delegación

1. Análisis de la tarea → identificar los dominios afectados
2. División en sub-agentes (si aplica)
3. Ejecución aislada por dominio
4. Integración por el agente principal
5. Validación: tests en verde, RuboCop y Brakeman limpios

---

## Reglas obligatorias

### Especificación y TDD
- Cada criterio Dado/Cuando/Entonces de `docs/especificacion.md` tiene **al menos un spec de sistema** que lo cita (`it "F1-C2: ..."`)
- Siempre **Red → Green → Refactor**. Sin código de producción sin test previo
- Si un cambio altera el comportamiento, **primero se cambia `docs/especificacion.md`**
- Cada bug lleva su test de regresión
- No se borra, se salta ni se debilita un test para que algo pase
- Ver `docs/testing.md`

### YAGNI
- Se construye lo que pide un criterio, no lo que «hará falta»
- Lo que está fuera del MVP (registro público, más roles que admin e invitado, blogs separados por usuario, comentarios, RSS, webcam, otras redes, varios idiomas) no entra ni «preparado»: nada de columnas, flags ni ramas de código para ello
- Gemas fuera de `docs/stack.md`: se consultan antes de añadirlas, con el motivo y la alternativa sin gema

### Arquitectura
- Controllers delgados: params → modelo → render/redirect
- **Sin callbacks de Active Record para efectos secundarios.** Renderizar, subir, publicar, purgar y medir se hace en jobs explícitos. Callbacks solo para normalizar y dar valores por defecto
- Transiciones de estado como métodos con nombre de verbo en el modelo (`publish!`, `schedule!`), que validan el estado de origen. Sin gemas de máquinas de estado
- **Nadie llama a YouTube, a LinkedIn ni a ffmpeg directamente**: van detrás de su adaptador (`Youtube::Client`, `Linkedin::Client`, `VideoRenderer`)
- Los jobs de difusión y de métricas no saben de qué canal se trata: hablan con `Channels::*`
- Patrones solo donde ya hay un problema, y registrados en `docs/patterns.md` en el mismo commit. Antes de introducir uno, mirar si alguno existente ya lo resuelve
- Reconocer los olores pronto y refactorizar (Ruby Science); ver `docs/code-quality.md`
- Ver `docs/architecture.md`

### Base de datos
- Sin N+1: `includes` / `preload`
- Constraints en la base de datos, no solo validaciones
- Columnas nuevas con `null: false` y `default` cuando aplique
- Nunca `drop_column` sin haber ignorado antes la columna en el modelo
- Los tiempos de vídeo son enteros en milisegundos (`*_ms`) y se manejan con `TimeRange`
- Ver `docs/data.md`

### Jobs (Solid Queue)
- Siempre idempotentes: releen el estado al ejecutarse y no repiten lo ya hecho
- Pasar IDs, no objetos
- Reintentos explícitos, con espera creciente para las llamadas externas
- Las tareas periódicas viven en `config/recurring.yml`
- Sin llamadas HTTP ni ffmpeg dentro de una transacción

### Seguridad y acceso
- Todo `/admin` exige sesión (`Admin::BaseController` con `authenticate_user!`) y un `authorize` de Pundit en cada acción. El blog público no hereda de ahí
- Los borradores y los programados no se pueden abrir por URL pública
- Los tokens de `Connection` van cifrados con Active Record Encryption y nunca se muestran ni se registran en logs
- ffmpeg se invoca con un array de argumentos, nunca con una cadena interpolada
- Ningún secreto en el repo: ni `.env`, ni `config/master.key`, ni tokens en cassettes de VCR
- Ver `docs/permissions.md`

### Vídeo y canales
- Ciclo de vida del vídeo, render y purga: ver `docs/video.md`
- Restricciones de YouTube y LinkedIn (auditoría, caducidad de tokens, métricas): ver `docs/canales.md`

### Diseño
- Todo con Tailwind, sin estilos inline. Solo los colores de la paleta (`black`, `plum`, `wine`, `mist`, `white`), definidos en `@theme` en `app/assets/tailwind/application.css`
- Diseño plano: sin sombras, degradados ni bordes. El vino y el ciruela no se usan como texto sobre negro (no se lee)
- Ver `docs/design-system.md`

### Entorno
- **Docker para todo.** Nada de instalar Ruby en local ni scripts `.sh` de arranque
- El contenedor `css` recompila Tailwind solo; no ejecutar builds a mano
- Ver `docs/operations.md`

### Idioma
- Código, clases, tablas y columnas en inglés
- Documentación, commits e interfaz en español

---

## Comandos

Todo pasa por Docker, desde la raíz del repo:

| Para | Comando |
|---|---|
| Levantar la app | `docker compose up` |
| Tests | `docker compose run --rm web bundle exec rspec` |
| Un archivo de tests | `docker compose run --rm web bundle exec rspec spec/system/admin_access_spec.rb` |
| Consola | `docker compose run --rm web bin/rails console` |
| Migraciones | `docker compose run --rm web bin/rails db:migrate` |
| Generadores | `docker compose run --rm web bin/rails generate …` |
| Estilo | `docker compose run --rm web bin/rubocop` |
| Seguridad | `docker compose run --rm web bin/brakeman` |

---

## Referencias

- `docs/especificacion.md`: visión, alcance, modelo, criterios de aceptación y decisiones (fuente de verdad del comportamiento)
- `docs/PLAN.md`: roadmap con checks (fuente de verdad del progreso)
- `docs/video.md`: ciclo de vida del vídeo, desde la grabación hasta la purga; ffmpeg y efectos
- `docs/canales.md`: YouTube y LinkedIn, lo que exigen, lo que caduca y lo que hay que pedir el día 1
- `docs/patterns.md`: patrones aplicados y previstos
- `docs/architecture.md`
- `docs/code-quality.md`: olores y refactorizaciones (Ruby Science)
- `docs/testing.md`
- `docs/data.md`
- `docs/permissions.md`
- `docs/stack.md`
- `docs/design-system.md`: paleta, Tailwind y reglas de uso
- `docs/operations.md`: cómo se levanta y se opera en desarrollo, y las trampas ya conocidas
