# Canales: YouTube y LinkedIn

Lo que depende de terceros, y por eso no se arregla con código. Los criterios están en `docs/especificacion.md` (F0, F5, F6 y F7).

---

## Lo que hay que pedir el día 1

Dos permisos tardan y no dependen de nosotros. Se piden en la Fase 0 del plan, antes de escribir una línea de las integraciones:

| Solicitud | Para qué | Sin ella | Pedida | Concedida |
|---|---|---|---|---|
| Auditoría de la API de YouTube (proyecto de Google Cloud) | Que los vídeos subidos por la app puedan ser públicos | **Todo vídeo queda privado para siempre**, y no se puede recurrir: hay que volver a subirlo | — | — |
| Acceso a Member Post Analytics de LinkedIn (`r_member_postAnalytics`) | Impresiones y reacciones por post | Solo se miden los clics al blog con `utm_source=linkedin` | — | — |

Al pedir cada una, se apunta la fecha aquí. Al resolverse, el resultado.

---

## YouTube

- **Proyecto sin verificar = vídeos privados.** Los vídeos que sube un proyecto de Google Cloud sin auditar quedan restringidos a privado aunque se pida `public`. El bloqueo no se recurre: hay que volver a subir el vídeo.
- **Mientras no haya auditoría, se desarrolla contra un canal de pruebas.** Nunca contra el canal real: un vídeo subido ahí sin auditoría queda inservible.
- **Cuota:** un proyecto nuevo tiene unas 100 subidas al día. De sobra para un autor.
- **Pantalla de consentimiento en producción.** Si se queda en modo «Testing», el token de refresco caduca a los 7 días. Hay que pasarla a producción aunque la app no esté verificada.
- La subida es **reanudable** (`google-apis-youtube_v3`): si se corta, se continúa desde donde iba.
- El vídeo se sube **privado** y se hace **público al publicar el post** (la hora la decide el blog).
- La descripción lleva el enlace al post con `utm_source=youtube`.

## LinkedIn

- **Publicar no necesita revisión.** El producto self-serve *Share on LinkedIn* da `w_member_social` sin pasar por la cola de partners.
- Se publica la **introducción del post y su enlace** con `utm_source=linkedin`, como contenido de tipo **artículo**, para que salga la tarjeta de vista previa. No se sube el vídeo nativo.
- **Las métricas por post necesitan aprobación** (Member Post Analytics, `r_member_postAnalytics`). **Pregunta abierta: ¿lo conceden a una app personal?**
- **Plan B, que no depende de nadie:** los clics que llegan de LinkedIn al blog, medidos con Ahoy por `utm_source=linkedin`. Funciona desde el primer día.
- **Los tokens caducan a los 60 días.** La app avisa 7 días antes y pide reconectar; con la conexión caducada no se publica.
- Cliente propio con Faraday contra `/rest/posts`: son 3 o 4 endpoints. Las cabeceras de versión de la API (`LinkedIn-Version`) se fijan en `Linkedin::Client` y en un solo sitio.

---

## Cómo se modela

- **`Connection`**: una por proveedor, compartida por todo el panel. Tokens cifrados y `expires_at`. «Válida» quiere decir no caducada y con más de 7 días por delante.
- **`Distribution`**: una por post y canal. Su `external_id` es la marca de «ya publicado»: con él, **nunca se vuelve a publicar**.
- **`Channels::Youtube` y `Channels::Linkedin`**: la Strategy. Cada una con `publish(distribution)` y `metrics(distribution)`. Los jobs de difusión y de métricas no saben de qué canal se trata; un canal nuevo (X, Bluesky, Mastodon, fuera del MVP) es una clase nueva.
- **`MetricSnapshot`**: una foto por difusión, métrica y día. La recoge `SyncMetricsJob` una vez al día.

## Idempotencia: el fallo que más se ve

Publicar dos veces en LinkedIn es visible para todo el mundo y no se deshace desde la app. Por eso:

- Antes de publicar, se comprueba `external_id`. Si lo hay, no se publica.
- El `external_id` se guarda **en cuanto la API responde**, antes de cualquier otra cosa.
- Caso difícil, sin resolver todavía (pregunta abierta en F6): LinkedIn crea la publicación pero la respuesta se pierde (timeout). Al reintentar, la app no sabe que existe. Hay que decidirlo antes de implementar F6-C3: consultar las publicaciones recientes antes de reintentar, o no reintentar automáticamente tras un timeout y dejar que decida el autor.

## UTM

| Canal | `utm_source` | Dónde va el enlace |
|---|---|---|
| YouTube | `youtube` | Descripción del vídeo |
| LinkedIn | `linkedin` | Enlace del artículo |

Ahoy clasifica las visitas por `utm_source` y, si no hay, por `referring_domain` (Google, directo, otros). Ver F7-C1.
