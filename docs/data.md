# Datos

## Base de datos

- Evaluar siempre: `NOT NULL`, `UNIQUE`, foreign keys y check constraints
- Índice para cualquier columna usada en `WHERE`, `ORDER` o `JOIN`
- `dependent:` explícito en todas las asociaciones
- PostgreSQL: se usa JSONB solo para los `params` de los efectos, que cambian de forma por tipo. Todo lo que se consulta o se filtra va en columnas

---

## Constraints que sostienen las reglas del dominio

Las reglas importantes van en la base de datos, no solo en una validación:

- `posts.slug`: único
- `videos.post_id`: único (0 o 1 vídeo por post)
- `distributions (post_id, channel)`: único (una difusión por canal y post)
- `distributions.external_id`: único donde no es nulo. Es la garantía de que una publicación externa no se registra dos veces
- `metric_snapshots (distribution_id, metric, captured_on)`: único. Es lo que hace idempotente la foto diaria
- `connections.provider`: único (una cuenta por proveedor: las conexiones son del blog, no de cada usuario)
- Check constraint en clips y efectos: `end_ms > start_ms`
- Check constraint en posts: `publish_at` no nulo cuando `status = scheduled`

---

## Tiempo

- Rails guarda en UTC; la aplicación trabaja en `Europe/Madrid` (`config.time_zone`). Las fechas que escribe el autor son de Madrid
- `publish_at` es cuándo debe publicarse; `published_at` es cuándo se publicó de verdad. No se confunden ni se derivan uno del otro
- `MetricSnapshot.captured_on` es una fecha (`date`), no un instante: es la foto de ese día
- Los tiempos de vídeo son **enteros en milisegundos** (`trim_start_ms`, `trim_end_ms`, `start_ms`, `end_ms`, `duration_ms`). Nunca `float` ni segundos con decimales. En el código se manejan con `TimeRange`

---

## Ficheros (Active Storage)

- Servicio `local`, en disco, también en producción, con un volumen persistente en Kamal. Los vídeos son temporales: S3 no aporta nada
- Direct uploads para los clips: el navegador sube el fichero sin pasar por el proceso de Rails
- **Dividir un clip no copia el fichero**: dos clips con el mismo blob. Por eso no se usa `has_one_attached` con `dependent: :purge` a ciegas: un blob solo se purga cuando ya no lo usa ningún clip
- Lo que queda tras YouTube: solo `videos.youtube_id`. Los blobs de clips y render se purgan (ver `docs/video.md`)

---

## Secretos

- `connections.access_token` y `refresh_token` cifrados con Active Record Encryption (claves en las credenciales de Rails, no en el repo)
- `filter_parameters` incluye los tokens, para que no salgan en los logs

---

## Migraciones

- Columnas nuevas con `null: false` y `default` cuando aplique
- Nunca renombrar columnas directamente: añadir, migrar datos, eliminar
- Nunca `drop_column` sin haber ignorado antes la columna en el modelo

---

## Consultas y rendimiento

- Evitar N+1: `includes` / `preload`
- Paginar el listado público del blog
- Los paneles de impacto agregan con Groupdate en la base de datos, no en Ruby

---

## Transacciones

- Cortas, y **sin llamadas HTTP ni ffmpeg dentro**. Primero se cierra el cambio de estado en la base de datos, se sale de la transacción y luego se habla con el exterior
- Si la llamada externa falla, el registro queda en un estado de error reintentable (`last_error` con el motivo), no en un estado a medias
