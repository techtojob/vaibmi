# Testing

## Metodología

Ciclo obligatorio: **Red → Green → Refactor**

1. Escribir el spec de sistema del criterio (`it "F1-C2: ..."`) y los unitarios que salgan de él
2. Verificar que falla **por la razón esperada**
3. Implementar el mínimo código para que pase
4. Refactorizar con todo en verde, buscando los olores de `docs/code-quality.md`
5. Al terminar, comprobarlo en la app de verdad (skill `run-app`)

---

## Reglas

- Cada criterio de `docs/especificacion.md` tiene al menos un spec de sistema que lo cita por su id (`F2-C4`). Un `grep -rn "F2-C4" spec/` dice qué lo cubre
- Sin código de producción sin test previo
- Cada bug incluye un test de regresión
- No se eliminan, se saltan (`skip`, `xit`, `pending`) ni se debilitan tests para que algo pase
- Todos los tests pasan antes de cerrar una tarea

---

## Stack

- RSpec: unitarios, requests y sistema
- Capybara + **Cuprite**: specs de sistema con Chromium headless, sin Selenium
- FactoryBot: datos de prueba, sin fixtures
- shoulda-matchers: validaciones y asociaciones
- **WebMock**: bloquea toda la red salvo `localhost`. Una llamada externa no prevista hace fallar el spec
- **VCR**: graba una vez las respuestas reales de YouTube y LinkedIn para los specs de sus adaptadores

## Entorno de ejecución

Los tests corren dentro del contenedor:

```bash
docker compose run --rm web bundle exec rspec
docker compose run --rm web bundle exec rspec spec/system/admin_access_spec.rb
```

Orden aleatorio. Un fallo que depende del orden se reproduce con la semilla que imprime la salida: `bundle exec rspec --seed 1234`.

---

## Lo externo: tres niveles

YouTube, LinkedIn y ffmpeg no se tocan en la mayoría de specs. Cada uno se prueba en su nivel:

| Nivel | Qué se usa | Dónde |
|---|---|---|
| Specs del adaptador | VCR (APIs) o ffmpeg real con ficheros diminutos | `spec/clients/`, `spec/renderers/` |
| Jobs, modelos y sistema | **Fakes con la misma interfaz** que el adaptador (`FakeYoutubeClient`, `FakeVideoRenderer`) | `spec/support/fakes/` |
| Contrato | Un spec compartido que corren el adaptador real y su fake | `spec/support/shared_examples/` |

El spec de contrato es lo que evita que el fake se quede atrás: si el adaptador real cambia su interfaz y el fake no, falla.

### VCR

- Las cassettes se graban **contra el canal de pruebas** de YouTube y una cuenta de LinkedIn de pruebas, nunca contra el canal real
- `filter_sensitive_data` para todos los tokens, ids de cliente y secretos. **Antes de commitear una cassette, se lee**: un token en el repo es un token filtrado
- Una cassette caducada se vuelve a grabar; no se edita a mano

### ffmpeg

- Los specs de `VideoRenderer` usan ffmpeg de verdad con clips de 1 o 2 segundos generados por el propio ffmpeg (`testsrc`, `sine`), no ficheros pesados en el repo
- Se comprueba el resultado, no el comando: duración del MP4 con `ffprobe`, y para el desenfoque, que la zona marcada cambia de verdad (ver F4b-C2)
- El resto de specs usan `FakeVideoRenderer`, que escribe un MP4 mínimo o falla a voluntad (para F4a-C5)

---

## Lo que aquí cuesta más de probar

### El tiempo

La programación es el corazón de F2.

- `ActiveSupport::Testing::TimeHelpers` (`travel_to`, `freeze_time`), nunca `sleep`
- Los bordes se prueban explícitamente: el minuto antes de `publish_at` y el minuto después
- Los jobs se prueban **por su efecto al ejecutarse**, no por haber sido encolados. Que `PublishDuePostsJob` esté en la cola no demuestra nada; que no publique dos veces si corre dos veces, sí
- Zona horaria: al menos un spec con una fecha en el cambio de hora de Madrid (último domingo de marzo y de octubre)

### La idempotencia

Es la regla que protege lo que no se puede deshacer. Specs explícitos para:

- Una `Distribution` con `external_id` no se vuelve a publicar aunque se reintente
- `PublishDuePostsJob` dos veces en el mismo minuto: un post publicado, una difusión por canal
- `SyncMetricsJob` dos veces el mismo día: una foto por métrica
- `PurgeVideoFilesJob` sobre un vídeo ya purgado no falla

### La grabación

`getDisplayMedia` abre un diálogo nativo que no se puede automatizar. En sistema se hace un stub del API en JS (devuelve un `MediaStream` de un `<canvas>`) y se comprueba que se pide con las opciones correctas y que el clip resultante llega por direct upload. El diálogo se verifica a mano.

### La purga

Borrar es irreversible, así que se prueba lo que **no** se borra: un vídeo subido pero no procesado conserva sus ficheros; un blob compartido por dos clips sobrevive al borrado de uno.

---

## Factories

- Mínimas y explícitas, sin lógica compleja
- Traits para los estados: `post` con `:draft`, `:scheduled`, `:published`, `:with_video`; `video` con `:ready`, `:uploaded`, `:processed`, `:failed`; `connection` con `:expired`, `:expiring_soon`

## Mocks

- Solo para lo externo (YouTube, LinkedIn, ffmpeg), y mejor con fakes que con `allow(...).to receive`
- No se mockea lógica de dominio propia

## Organización

- `spec/models/`: dominio, validaciones, transiciones, `TimeRange`
- `spec/requests/`: HTTP y acceso
- `spec/system/`: un archivo por funcionalidad o flujo, con los criterios citados
- `spec/jobs/`: un archivo por job
- `spec/clients/`, `spec/renderers/`: adaptadores
- `spec/support/`: Capybara/Cuprite, WebMock, VCR, fakes y ejemplos compartidos
- `spec/factories/`: una factory por modelo
