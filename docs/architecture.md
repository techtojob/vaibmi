# Arquitectura

## Reglas generales

- Controllers delgados: params → modelo → render/redirect
- Sin callbacks para efectos secundarios
- Concerns: último recurso
- Composición sobre herencia; la única herencia prevista es la STI de efectos
- Más sobre cómo escribir el código en `docs/code-quality.md`; patrones en `docs/patterns.md`

---

## Dónde vive cada cosa

| Qué | Dónde | Ejemplos |
|---|---|---|
| Panel del autor | `app/controllers/admin/` | `Admin::PostsController`, `Admin::PublicationsController`, `Admin::VideosController`, `Admin::ClipsController` |
| Blog público | `app/controllers/blog/` | `Blog::PostsController` (`/blog`, `/blog/:slug`) |
| Dominio y transiciones | `app/models/` | `Post#publish!`, `Video#mark_ready!`, `Distribution#mark_published!` |
| Value Objects | `app/models/` | `TimeRange` |
| Efectos secundarios | `app/jobs/` | `PublishDuePostsJob`, `RenderVideoJob`, `UploadVideoJob`, `PurgeVideoFilesJob`, `SyncMetricsJob` |
| Adaptadores externos | `app/clients/` | `Youtube::Client`, `Linkedin::Client` |
| Render | `app/renderers/` | `VideoRenderer` |
| Canales | `app/models/channels/` (ver nota) | `Channels::Youtube`, `Channels::Linkedin` |
| Comportamiento en el navegador | `app/javascript/controllers/` | `recorder_controller`, `trim_controller`, `effects_preview_controller` |

**Nota sobre `Channels::*`:** `app/channels/` es la carpeta de Action Cable en Rails, y meter ahí las estrategias de publicación confunde a cualquiera que llegue. Por eso las estrategias van en `app/models/channels/`, y Zeitwerk las carga como `Channels::Youtube`.

Las carpetas nuevas (`app/clients/`, `app/renderers/`) se crean cuando entra la primera clase que las necesita, no antes.

---

## Callbacks de Active Record

Permitidos: normalización simple (generar el `slug`, recortar espacios) y valores por defecto.
Prohibidos: encolar jobs, llamar a APIs, ejecutar ffmpeg, tocar otros modelos.

**En Vaibmi esto importa más de lo normal.** Casi todo lo que pasa tiene un efecto fuera de la base de datos que no se puede deshacer: una publicación en LinkedIn, un vídeo subido, un fichero borrado. Si esos efectos cuelgan de un `after_save`, un `update` inocente en un spec o en la consola publica en tu perfil. Los efectos se piden a propósito, encolando el job que los hace.

---

## Transiciones de estado

Tres máquinas pequeñas, con `enum` y métodos de transición en el modelo (State ligero, sin gema):

| Modelo | Estados | Quién transiciona |
|---|---|---|
| `Post` | `draft` → `scheduled` → `published` (y `scheduled` → `draft`) | El autor desde el panel; `PublishDuePostsJob` a la hora |
| `Video` | `editing` → `rendering` → `ready` → `uploading` → `uploaded` → `processed`; `failed` desde render o subida | `RenderVideoJob`, `UploadVideoJob`, la comprobación de procesado |
| `Distribution` | `pending` → `published`; `failed` (reintentable) | El job de difusión vía `Channels::*` |

Los nombres exactos de los estados de `Video` y `Distribution` se fijan al implementarlos; los de `Post` vienen de la especificación.

Reglas:

- Cada transición comprueba el estado de origen y falla con un error claro si no es válido. No hay `update(status: ...)` fuera del modelo.
- **Idempotentes:** pedir `publish!` a un post ya publicado no lo publica dos veces ni relanza difusiones.
- Las transiciones que disparan algo fuera (publicar, subir) devuelven el control al job, que es quien habla con el exterior. El modelo no encola nada.

---

## El flujo de publicación

`PublishDuePostsJob` corre cada minuto (`config/recurring.yml`):

1. Busca posts `scheduled` con `publish_at <= ahora`.
2. Si el post tiene vídeo sin `youtube_id`, **no lo publica**: lo deja programado con el aviso para el calendario.
3. Si no, lo publica en una transacción corta, **y después**, fuera de ella, encola: hacer público el vídeo en YouTube y una difusión por cada canal activo con conexión válida.

Publicar a mano desde el panel sigue el mismo camino desde el paso 2.

---

## Vistas y front

- ERB con partials para lo repetido
- Turbo Frames y Turbo Streams para actualizaciones parciales (estado del render, lista de clips)
- Stimulus: un controller por comportamiento y sin lógica de negocio. El servidor decide; el navegador graba, previsualiza y envía
- Las pantallas con JS de verdad son dos, y se acotan:
  - **Grabación** (`recorder_controller`): `getDisplayMedia`, `MediaRecorder`, direct upload. No decide nada del montaje
  - **Editor** (recorte y efectos): marca tiempos y zonas sobre el `<video>` y los envía. La previsualización es CSS aproximado; no intenta imitar a ffmpeg
- Tailwind con clases del sistema, sin estilos inline. Paleta y reglas en `docs/design-system.md`
