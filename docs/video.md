# El vídeo

El vídeo es lo que distingue a Vaibmi de un blog cualquiera, y también lo que más puede salir mal: ficheros grandes, un binario externo, una API que tarda en procesar y un borrado que no se deshace. Este documento cuenta su ciclo de vida entero. Los criterios están en `docs/especificacion.md` (F3, F4a, F4b y F5).

---

## La regla

**El vídeo vive en disco solo hasta que YouTube lo procesa.** Después solo queda su `youtube_id`. No hay archivo de vídeos en el servidor, ni copia de seguridad de los clips: YouTube es el almacenamiento.

Consecuencia: **todo lo que se quiera cambiar del montaje se cambia antes de subir.** Una vez purgado, volver a montar es volver a grabar.

---

## Ciclo de vida

```
grabar / insertar clips ─► montar (recortes, orden, efectos) ─► renderizar
        F3, F4a-C3               F4a-C1, C2 · F4b                F4a-C4
                                                                   │
                                     ┌─── falla ─► failed (last_error, reintentable)
                                     ▼
                                   ready ─► subir como privado ─► uploaded (youtube_id)
                                              F5-C1, C2                 │
                                                                        ▼
                                          processed ◄── YouTube confirma el procesado
                                          (se purgan clips y render)     F5-C3
                                                                        │
                                          público ◄── se publica el post
                                                       F5-C5
```

| Paso | Quién | Qué deja |
|---|---|---|
| Grabar | `recorder_controller` (navegador) | Un `Clip` `video` con su WebM, al final de la lista |
| Insertar | Formulario del editor | Un `Clip` `video` o `image` (5 s por defecto) |
| Recortar | Editor | `trim_start_ms` / `trim_end_ms`; el fichero no se toca |
| Dividir | Editor | Dos clips con recortes distintos y **el mismo blob** |
| Renderizar | `RenderVideoJob` → `VideoRenderer` | `Video#rendered` (MP4) y estado `ready`, o `failed` con el mensaje |
| Subir | `UploadVideoJob` → `Youtube::Client` | `youtube_id`, privado, con título, descripción y enlace con `utm_source=youtube` |
| Comprobar procesado | Tarea recurrente → `Youtube::Client` | Cuando YouTube dice que está procesado: `PurgeVideoFilesJob` |
| Purgar | `PurgeVideoFilesJob` | Se borran clips y render; queda `youtube_id` |
| Hacer público | Al publicar el post | El vídeo pasa a público en YouTube |
| Huérfanos | Tarea diaria | Borra blobs sin dueño de más de 24 h (grabaciones abandonadas) |

---

## Render con ffmpeg

- **Un solo punto de entrada: `VideoRenderer`.** Recibe el vídeo (clips en orden, con sus `TimeRange`, y sus efectos) y devuelve un MP4 o un error con el stderr de ffmpeg recortado. Nadie más ejecuta ffmpeg.
- **Argumentos como array** (`Open3.capture3("ffmpeg", *args)`), nunca una cadena con interpolación: los textos de `TextEffect` los escribe el autor y acaban en la línea de comandos. Además, el texto del filtro `drawtext` tiene su propio escapado (`:`, `'`, `\`, `%`), que se hace en `TextEffect` y tiene spec.
- **Cada efecto sabe su filtro** (`ffmpeg_filter`) y su estilo de previsualización (`preview_style`). `VideoRenderer` los encadena sin preguntar el tipo.
- Los clips de distinta resolución o proporción se escalan al formato de salida (se propone 1080p a 30 fps, pregunta abierta en F4a).
- Las imágenes entran como clip de duración fija (`-loop 1 -t`).
- El render corre en `jobs`, no en `web`: un render bloquea un hilo durante minutos.
- Mientras un vídeo está `rendering` no se edita su montaje.

## Previsualización

CSS sobre el `<video>` del navegador: un `<div>` posicionado para el texto, `backdrop-filter: blur()` para el desenfoque, `transform: scale()` para el zoom. Es **aproximada a propósito**: imitar a ffmpeg en el navegador sería otro motor de render que mantener. Lo que cuenta es el MP4.

---

## Purga: lo que se borra y lo que no

Borrar es irreversible, así que las condiciones van escritas:

- Se purga **solo** tras la confirmación de procesado de YouTube, no tras la subida. Un vídeo subido pero no procesado aún puede fallar en YouTube y habría que volver a subirlo.
- Un blob se borra cuando **ya no lo usa ningún clip** (dividir comparte fichero).
- La purga es idempotente: sobre un vídeo ya purgado no hace nada.
- Si la purga falla, se reintenta; un fallo persistente se ve en el panel. Una purga que falla en silencio llena el disco.

---

## Lo que puede fallar

| Fallo | Qué pasa | Criterio |
|---|---|---|
| ffmpeg falla | `failed` con el mensaje; el autor reintenta | F4a-C5 |
| La subida se corta | Se reanuda (subida reanudable de YouTube) o se reintenta con espera creciente | F5-C2 |
| La conexión de YouTube caduca | No se sube; aviso de reconectar en el panel | F0-C4 |
| Llega la hora del post y el vídeo no está en YouTube | El post sigue programado, con aviso en el calendario | F2-C4 |
| Sin auditoría de YouTube | El vídeo queda privado aunque se pida público, y no se puede recurrir | ver `docs/canales.md` |
