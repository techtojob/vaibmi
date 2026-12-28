# Vaibmi — Especificación inicial

18 de noviembre de 2026 · Marcos. Original en PDF: `docs/especificacion-inicial.pdf`.

Es la fuente de verdad del comportamiento: los criterios de aceptación de cada funcionalidad están aquí, y si algo cambia, se cambia aquí primero.

---

## Visión y alcance

Un devlog personal con estudio integrado: escribes la entrada, grabas la pantalla, recortas el vídeo, lo subes a YouTube, lo difundes en LinkedIn y ves qué canal te trae impacto. Es **un solo blog** con acceso al panel **por invitación**; el público solo lee.

### Dentro del MVP

- Entradas en Markdown con borrador, programación y calendario mensual.
- Grabación de pantalla y micro desde el navegador, en uno o varios clips.
- Edición: recortar, dividir y unir clips; insertar otros vídeos e imágenes; textos superpuestos, zoom y desenfoque de zonas.
- Subida a YouTube y borrado del fichero local en cuanto YouTube confirma que lo ha procesado.
- Difusión en el perfil personal de LinkedIn: la introducción del post y su enlace.
- Panel de impacto por entrada y por canal: blog, YouTube y LinkedIn.

### Fuera del MVP (YAGNI hasta que haga falta)

- Registro público, más roles que admin e invitado, blogs separados por usuario, comentarios, newsletter, RSS.
- Transiciones, música de fondo y webcam.
- Otras redes (X, Bluesky, Mastodon): la arquitectura de canales las admite sin rediseñar.
- Blog en varios idiomas.

---

## Stack

Lo que trae Rails 8 por defecto más siete piezas externas: PostgreSQL, Devise, ffmpeg, simple_calendar, Ahoy, los clientes de Google y Cuprite. Detalle y versiones en `docs/stack.md`.

| Pieza | Elección | Por qué |
|---|---|---|
| Lenguaje y framework | Ruby 4.0 · Rails 8.1 | Últimas estables (8.2 aún está en edge) |
| Base de datos | PostgreSQL | JSONB para los parámetros de los efectos |
| Jobs y programación | Solid Queue con tareas recurrentes (`config/recurring.yml`) | Publicación programada, render, subidas y métricas sin Redis ni cron |
| Front | Hotwire (Turbo + Stimulus), importmap, Tailwind (`tailwindcss-rails`) | Lo de serie; sin build de JS |
| Contenido | Markdown en una columna de texto, renderizado con `commonmarker` | Blog técnico con bloques de código; texto plano y versionable |
| Ficheros | Active Storage en disco local, con direct uploads | Los vídeos son temporales: S3 no aporta nada |
| Grabación | `getDisplayMedia` + `MediaRecorder` (WebM) en un controlador Stimulus | APIs nativas del navegador, cero dependencias |
| Edición y render | ffmpeg en la imagen Docker, envuelto en una clase propia | Las gemas de ffmpeg están poco mantenidas; son dos comandos |
| Calendario | `simple_calendar` | Vista mensual en HTML, fácil de estilar con Tailwind |
| Acceso | Devise con `recoverable` y sin `registerable` | Al panel se entra por invitación |
| Permisos | Pundit, con el rol en `User` | Dos roles fijos: admin e invitado |
| Cuentas conectadas | OmniAuth (Google y LinkedIn); tokens cifrados con Active Record Encryption | OAuth estándar sin reinventarlo |
| YouTube | `google-apis-youtube_v3` | Subida reanudable y estadísticas oficiales |
| LinkedIn | Cliente propio con Faraday contra `/rest/posts` | Son 3 o 4 endpoints; una gema no compensa |
| Analítica del blog | Ahoy en modo sin cookies + Chartkick y Groupdate | Visitas por origen (UTM y referer) sin servicio externo |
| Tests | RSpec, FactoryBot, Capybara + Cuprite, WebMock y VCR | Cuprite evita Selenium en Docker; VCR graba respuestas reales de las APIs una vez |
| Calidad | `rubocop-rails-omakase`, Brakeman | Vienen con `rails new` |
| Entorno local | Docker: `docker compose up` levanta PostgreSQL, web, Tailwind y Solid Queue; ffmpeg y Chromium en la imagen | Sin scripts `.sh` de arranque |
| Despliegue | Kamal 2 a un VPS | Lo de serie en Rails 8 |

---

## Restricciones de YouTube y LinkedIn

Hay dos permisos que dependen de terceros y **se piden el día 1**: la auditoría de la API de YouTube y el acceso a métricas de LinkedIn. Sin la auditoría, los vídeos subidos por la app nunca podrán ser públicos. Detalle operativo en `docs/canales.md`.

### YouTube

- Los vídeos que sube un proyecto de Google Cloud sin verificar quedan restringidos a privado, aunque se pida `public`. Para levantarlo, el proyecto tiene que pasar una auditoría de los términos de servicio.
- Ese bloqueo no se puede recurrir: hay que volver a subir el vídeo. Mientras no haya auditoría, se desarrolla contra un canal de pruebas.
- Un proyecto nuevo tiene unas 100 subidas al día: de sobra.
- Si la pantalla de consentimiento OAuth se queda en modo «Testing», el token de refresco caduca a los 7 días. Hay que pasarla a producción aunque la app no esté verificada.

### LinkedIn

- Publicar en el perfil propio no necesita revisión: el producto self-serve *Share on LinkedIn* da el permiso `w_member_social` sin pasar por la cola de partners. Admite texto, enlaces, imágenes y vídeo.
- Las métricas por post (impresiones, reacciones, visualizaciones) salen de la *Member Post Analytics API*, con el permiso `r_member_postAnalytics`. Su acceso pasa por un proceso de aprobación. **Pregunta abierta: ¿lo conceden a una app personal?**
- Plan B, que no depende de nadie: medir los clics que llegan de LinkedIn al blog con `utm_source=linkedin`.
- Los tokens caducan a los 60 días: la app avisa antes y pide reconectar.

---

## Modelo de dominio

Ocho modelos propios y las tablas de Ahoy. El vídeo vive en el disco solo entre la grabación y la confirmación de YouTube; después solo queda su `youtube_id`.

| Modelo | Responsabilidad | Campos clave |
|---|---|---|
| `User` | Quien entra al panel | `email`, `role` (admin / guest) |
| `Post` | Entrada del blog | `title`, `slug`, `body` (Markdown), `intro`, `status` (draft / scheduled / published), `publish_at`, `published_at` |
| `Video` | Vídeo de una entrada (0 o 1 por post) | `title`, `description`, `status`, `youtube_id`, `has_one_attached :rendered`, `last_error` |
| `Clip` | Trozo del montaje: grabado, subido o imagen | `position`, `kind` (video / image), `has_one_attached :file`, `trim_start_ms`, `trim_end_ms`, `duration_ms` (imágenes) |
| `Effect` (STI: `TextEffect`, `ZoomEffect`, `BlurEffect`) | Efecto sobre la línea de tiempo del vídeo | `video_id`, `type`, `start_ms`, `end_ms`, `params` (JSONB: texto, posición, región) |
| `Distribution` | Difusión de un post en un canal | `channel` (youtube / linkedin), `status`, `external_id`, `external_url`, `published_at`, `last_error` |
| `Connection` | Cuenta externa conectada | `provider`, `access_token` y `refresh_token` (cifrados), `expires_at` |
| `MetricSnapshot` | Foto diaria de una métrica | `distribution_id`, `metric` (views, likes, comments, impressions…), `value`, `captured_on` |
| `Ahoy::Visit`, `Ahoy::Event` | Visitas al blog | `utm_source`, `referring_domain`, `landing_page` |

### Reglas que atraviesan el modelo

- **La hora la decide el blog.** El vídeo se sube a YouTube como privado en cuanto está renderizado, y pasa a público cuando se publica el post.
- Un post programado con vídeo **no se publica si su vídeo aún no está en YouTube**: se queda programado y avisa.
- Una `Distribution` con `external_id` **nunca se vuelve a publicar**. Los reintentos son idempotentes.
- Zona horaria de la app: `Europe/Madrid`.

### Ciclo de vida del vídeo y del post

```
Vídeo:  Grabar clips ──► Montaje y efectos ──► Renderizar MP4
        (Stimulus +       (clips, cortes,       (RenderVideoJob · ffmpeg)
         MediaRecorder)    textos, zoom)                │
                                                        ▼
        Purgar clips y MP4 ◄── YouTube lo procesa ◄── Subir como privado
        (PurgeVideoFilesJob)   (se guarda youtube_id)  (UploadVideoJob)
                                       ┆ youtube_id
Post:   Post programado ──────► ¿Vídeo en YouTube? ──sí──► Publicar post ──► Métricas diarias
        (PublishDuePostsJob)          │                    (vídeo público    (SyncMetricsJob)
              ▲                       no                    · LinkedIn)
              └── cada minuto ── Sigue programado
                                 (aviso en el calendario)
```

El post espera a que su vídeo tenga `youtube_id`, y los ficheros se borran en cuanto YouTube confirma el procesado. Detalle en `docs/video.md`.

---

## Funcionalidades

Nueve funcionalidades, cada una con criterios Dado / Cuando / Entonces. **Cada criterio se convierte en un spec de sistema en RSpec antes de escribir código**, y ese spec lleva el identificador del criterio en su descripción (`it "F1-C2: ..."`), para que se pueda buscar qué test cubre qué.

Este documento es la fuente de verdad del comportamiento: **si la implementación cambia un comportamiento, primero se cambia aquí**, en el mismo PR. Mientras una pregunta abierta no se responda, lo marcado como «se propone» es lo que se implementa.

### F0 · Acceso y cuentas conectadas

- **C1.** Dado que no he iniciado sesión, cuando visito `/admin`, entonces me lleva al login.
- **C2.** No hay registro público: ni enlace ni ruta. La primera cuenta se crea con las semillas o la consola; las demás, por invitación (C7).
- **C3.** Cuando conecto YouTube o LinkedIn, entonces se guardan los tokens cifrados y veo cuándo caducan.
- **C4.** Dada una conexión caducada o a menos de 7 días de caducar, cuando abro el panel, entonces veo un aviso para reconectar. No se intenta publicar en ese canal.
- **C5.** Dada una cuenta, cuando pido recuperar la contraseña, entonces recibo un correo con un enlace para elegir otra. El enlace caduca a las 6 horas, sirve una sola vez y deja de valer si pido otro. Al cambiarla, la anterior deja de funcionar y se cierran las demás sesiones.
- **C6.** Cuando el acceso o la recuperación fallan, entonces el mensaje es el mismo exista o no la cuenta.
- **C7.** Dado que soy admin, cuando invito a alguien por su correo desde el panel, entonces se crea su cuenta de invitado y recibe un enlace para elegir su contraseña. El enlace no caduca y sirve una sola vez. Hasta que la elige no puede entrar.
- **C8.** Dado un correo que ya tiene cuenta o que no es válido, cuando lo invito, entonces veo el error y no se envía nada. Dada una invitación pendiente, cuando la reenvío, entonces le vuelve a llegar el correo.
- **C9.** Dado que soy admin, cuando quito a un invitado, entonces pierde el acceso en el acto, aunque tenga la sesión abierta, y su invitación pendiente deja de valer. Un admin no se puede quitar desde el panel.
- **C10.** Dado que soy invitado, entonces entro al panel y genero contenido, pero no puedo ver, invitar ni quitar invitados.

Leer el blog no necesita cuenta. Preguntas abiertas: ¿quién conecta YouTube y LinkedIn (C3)? Se propone que solo el admin, porque son sus cuentas.

### F1 · Entradas y blog público

- **C1.** Dado un borrador, cuando lo previsualizo, entonces veo el Markdown renderizado con resaltado de código.
- **C2.** Dado un post publicado, cuando un visitante abre `/blog/:slug`, entonces lo ve con su vídeo de YouTube incrustado si lo tiene.
- **C3.** Los borradores y los programados no aparecen en el listado público ni se pueden abrir por URL.
- **C4.** Cuando un visitante abre la página de inicio (`/`), entonces ve la portada pública de Vaibmi.
- **C5.** Dado que soy invitado, entonces en el panel veo todas las entradas, pero solo puedo editar, publicar y borrar las mías. Un admin puede con todas, también con las que se han quedado sin autor.

Decisiones cerradas de F1:
- **Autoría:** cada post guarda `user_id` opcional (`on_delete: :nullify`). Si se quita a un invitado (`F0-C9`), sus entradas publicadas se conservan con autor nulo.
- **Borradores y programados por URL:** devuelven `404 Not Found`, para no confirmar que existen.
- **Slug congelado:** una vez publicado el post, el `slug` no se puede cambiar (cambiarlo rompería enlaces ya difundidos).

### F2 · Programación y calendario

- **C1.** Dado un borrador, cuando le pongo fecha y hora futuras, entonces pasa a programado y aparece ese día en el calendario mensual.
- **C2.** Dado un programado, cuando cambio su fecha, entonces se publica en la nueva y no en la antigua.
- **C3.** Dado un programado cuya hora ha llegado, cuando corre el job de publicación (cada minuto), entonces queda publicado y se lanzan sus difusiones.
- **C4.** Dado un programado con vídeo que aún no está en YouTube, cuando llega la hora, entonces sigue programado y el calendario lo marca con un aviso.

Hasta F6 no hay difusiones que lanzar: en la iteración 3, C3 se comprueba con «queda publicado».

### F3 · Grabación de pantalla

- **C1.** Cuando pulso Grabar, entonces el navegador me pide qué pantalla o ventana compartir y si uso el micro.
- **C2.** Cuando paro la grabación, entonces el clip se sube por direct upload y aparece al final de la lista de clips del vídeo.
- **C3.** Dado un vídeo con varios clips, cuando los reordeno, entonces se guarda el nuevo orden.

El diálogo nativo de C1 no se puede automatizar: se prueba que se llama a `getDisplayMedia` con las opciones correctas (con un stub en JS) y el diálogo se verifica a mano.

### F4a · Montaje y render

- **C1.** Dado un clip, cuando marco inicio y fin en la previsualización, entonces se guarda el recorte sin tocar el fichero original.
- **C2.** Dado un clip, cuando lo divido en un punto, entonces quedan dos clips con recortes distintos que comparten el mismo fichero, sin copiarlo.
- **C3.** Cuando subo un vídeo o una imagen desde mi equipo, entonces entra como clip. Una imagen dura 5 segundos por defecto y puedo cambiarlo.
- **C4.** Cuando pulso Renderizar, entonces un job genera un MP4 con los clips recortados en orden, aplica los efectos y el vídeo pasa a listo.
- **C5.** Si ffmpeg falla, entonces el vídeo queda en error con el mensaje y puedo reintentar.

Preguntas abiertas: resolución y fps de salida (se propone 1080p a 30 fps). Un fichero compartido tras dividir se borra solo cuando ya no lo usa ningún clip.

### F4b · Efectos

- **C1.** Cuando añado un texto con tramo y posición, entonces lo veo sobre la previsualización en ese tramo y sale en el render.
- **C2.** Cuando marco una zona y un tramo para desenfocar, entonces esa zona sale desenfocada en el render (emails, tokens, datos de clientes).
- **C3.** Cuando marco un rectángulo y un tramo de zoom, entonces el render amplía ese rectángulo durante el tramo.
- **C4.** La previsualización en el navegador es aproximada (CSS sobre el `<video>`); el resultado que cuenta es el render de ffmpeg.

Preguntas abiertas: ¿coordenadas en píxeles o en proporción 0–1? Se propone proporción. ¿El tramo de un efecto va sobre la línea de tiempo del vídeo o se ata a un clip?

### F5 · Subida a YouTube y purga

- **C1.** Dado un vídeo listo y YouTube conectado, cuando se sube, entonces va como privado, con título, descripción y enlace al post con `utm_source=youtube`, y se guarda su `youtube_id`.
- **C2.** Si la subida se corta, entonces se reanuda o se reintenta con espera creciente.
- **C3.** Cuando YouTube confirma que ha procesado el vídeo, entonces se borran clips y render y solo queda el `youtube_id`.
- **C4.** Un job diario borra los ficheros huérfanos de más de 24 horas (grabaciones abandonadas).
- **C5.** Cuando se publica el post, entonces su vídeo pasa a público.

Preguntas abiertas: ¿cómo se sabe que YouTube ha procesado el vídeo? Se propone consultar su estado periódicamente, sin exponer endpoints públicos.

### F6 · Difusión en LinkedIn

- **C1.** Dado un post publicado con LinkedIn activado, entonces se crea una publicación en mi perfil con la introducción del post y su enlace con `utm_source=linkedin`.
- **C2.** El enlace se envía como contenido de tipo artículo, para que salga con tarjeta de vista previa.
- **C3.** Si falla, entonces la difusión queda en error con el motivo y puedo reintentar sin duplicar la publicación.

Preguntas abiertas: ¿«LinkedIn activado» es una casilla por post o un ajuste global? Se propone casilla por post, marcada por defecto. Si LinkedIn crea la publicación pero la respuesta se pierde, ¿cómo se evita el duplicado al reintentar? Hay que decidirlo antes de implementar C3.

### F7 · Impacto por canal

- **C1.** Blog: visitas por origen (LinkedIn, YouTube, Google, directo, otros) a partir de UTM y referer, por post y en total.
- **C2.** YouTube: vistas, me gusta y comentarios por vídeo, con una foto diaria.
- **C3.** LinkedIn: clics al blog desde el primer día; impresiones y reacciones cuando haya acceso a la API de métricas.
- **C4.** Panel por post: evolución diaria y totales por canal. Panel global: posts ordenados por impacto.

Preguntas abiertas: ¿qué fórmula define «impacto» para ordenar el panel global? ¿Se excluyen las visitas del propio autor?

---

## Patrones de diseño

Seis patrones de partida, cada uno ligado a un problema que ya existe en la spec. Se reutilizan donde encajan: el Strategy de canales sirve para publicar y para medir, y el mismo Value Object de tiempos sirve para clips y efectos. El registro vivo está en `docs/patterns.md`.

| Patrón | Dónde | Problema que resuelve |
|---|---|---|
| Adapter (gateway) | `Youtube::Client`, `Linkedin::Client`, `VideoRenderer` (ffmpeg) | Aísla APIs y binarios externos. En los tests se sustituyen por fakes con la misma interfaz |
| Strategy | `Channels::Youtube`, `Channels::Linkedin`, con `publish(distribution)` y `metrics(distribution)` | Los jobs de difusión y de métricas no saben qué canal tratan. Un canal nuevo es una clase nueva |
| Polimorfismo en lugar de condicional (STI) | `TextEffect`, `ZoomEffect`, `BlurEffect`, cada uno con `ffmpeg_filter` y `preview_style` | El render y la previsualización no preguntan por el tipo de efecto. Un efecto nuevo es una clase nueva |
| State (ligero) | Enums de `Post`, `Video` y `Distribution` con métodos de transición que validan el estado de origen | Tres máquinas pequeñas no justifican una gema como AASM |
| Value Object | `TimeRange` (inicio y fin) en `Clip` y `Effect` | Validación y formato de tiempos en un solo sitio, compartido por ffmpeg, la vista, los recortes y los efectos |
| Efectos explícitos en jobs | `PublishDuePostsJob`, `RenderVideoJob`, `UploadVideoJob`, `PurgeVideoFilesJob`, `SyncMetricsJob` | Evita callbacks de Active Record para efectos secundarios, uno de los olores que describe Ruby Science |

Descartados por ahora: Presenter o Decorator, Form Object, service objects genéricos y pub/sub. Entran cuando aparezca el olor que tratan, no antes.

---

## Flujo de trabajo TDD

> Cambio sobre el original (2026-12-09): **no hay carpeta `specs/`** con `spec.md`, `plan.md` y `tasks.md` por funcionalidad. Los criterios viven en este documento y el progreso en `docs/PLAN.md`. Así no hay dos sitios que puedan contradecirse, ni una carpeta `specs/` que se confunda con el `spec/` de RSpec.

1. Los criterios de aceptación de este documento son el punto de partida de cada tarea.
2. Por tarea: rojo (spec de sistema del criterio + specs unitarios), verde y refactor, buscando los olores de Ruby Science (`docs/code-quality.md`).
3. Antes de introducir un patrón, se mira si uno de `docs/patterns.md` ya lo resuelve. Si entra uno nuevo, se registra allí en el mismo commit.
4. Si la implementación cambia el comportamiento, primero se cambia este documento.

---

## Roadmap

Nueve iteraciones; al final de cada una ya se puede usar algo. Las dos solicitudes externas van el primer día porque tardan y no dependen de nosotros. El estado vivo de cada iteración está en `docs/PLAN.md`.

1. **Base:** `rails new` con PostgreSQL, Docker con `docker compose up`, RSpec y Devise. El mismo día: pedir la auditoría de YouTube y el acceso a Member Post Analytics de LinkedIn.
2. **F1 · Entradas y blog:** ya se puede escribir y publicar a mano.
3. **F2 · Programación y calendario:** se publica a una hora y se ve en el mes.
4. **F3 · Grabación:** se graban clips desde el admin.
5. **F4a · Montaje y render:** se recortan, dividen, unen e insertan clips; sale un MP4.
6. **F0 conexiones + F5 · YouTube y purga:** el vídeo sube solo y el disco queda limpio.
7. **F6 · LinkedIn:** cada publicación se difunde sola.
8. **F4b · Efectos:** textos, zoom y desenfoque. Van después del circuito completo porque lo enriquecen, no lo desbloquean.
9. **F7 · Impacto:** primero Ahoy (blog por origen), luego YouTube, y LinkedIn cuando llegue el acceso.

---

## Decisiones

Todas las decisiones de partida están tomadas.

| Decisión | Elegido |
|---|---|
| Nombre | **Vaibmi** (por Vmvwebworks), dominio `vaibmi.com` |
| LinkedIn | Enlace al post del blog con su introducción |
| Alcance de la edición | Recortar, dividir y unir clips; insertar vídeos e imágenes; textos, zoom y desenfoque de zonas |
| Webcam | Fuera de alcance por ahora |
| Formato del contenido | Markdown |
| Base de datos | PostgreSQL |
| Acceso | Devise, por invitación desde el panel y sin registro público |
| Despliegue | Kamal 2 en un VPS |
