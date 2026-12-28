# Registro de patrones

Cada patrón que entra en el código se registra aquí **en el mismo commit**. Antes de proponer uno nuevo, se mira esta lista: si uno existente ya resuelve el problema, se reutiliza.

Cada patrón tiene su ficha. Mientras solo existe en la especificación, su estado es **previsto**; cuando entra en el código, se edita la misma ficha: estado «aplicado» con la fecha, la ubicación real y la alternativa descartada si la hay.

---

## Patrones

Los seis de la especificación, más los que han entrado después. Cada uno espera a la tarea donde aparece su problema; no se introduce antes.

### Policy · `ApplicationPolicy`, `DashboardPolicy`, `UserPolicy`, `PostPolicy`
- **Estado:** aplicado el 2026-12-16, en `app/policies/` con Pundit. `PostPolicy`, el 2026-12-28: es la primera que mira de quién es el registro, no solo el rol.
- **Problema:** admin e invitado no pueden hacer lo mismo, y preguntar por el rol en cada controlador y vista acaba dejando un hueco.
- **Regla:** nadie pregunta `admin?` fuera de una política. Cada política declara solo las acciones que se usan; una sin declarar falla con `NoMethodError`.
- **Alternativa descartada:** `rolify`, pensado para roles dinámicos.

### Adapter (gateway) · `Youtube::Client`, `Linkedin::Client`, `VideoRenderer`
- **Estado:** previsto. Entra con F4a (`VideoRenderer`), F5 (`Youtube::Client`) y F6 (`Linkedin::Client`).
- **Problema:** las APIs externas y el binario de ffmpeg no se pueden llamar en los tests, y su interfaz no es la que necesita el dominio.
- **Regla:** ningún modelo, job ni controlador llama a Google, a LinkedIn o a ffmpeg directamente. En los tests se sustituyen por fakes con la misma interfaz; los specs del propio adaptador usan VCR (APIs) o ficheros reales pequeños (ffmpeg).

### Strategy · `Channels::Youtube`, `Channels::Linkedin`
- **Estado:** previsto. Entra con F5 o F6, el que llegue primero a necesitar `publish`.
- **Problema:** los jobs de difusión y de métricas tendrían un `case channel` cada uno.
- **Interfaz:** `publish(distribution)` y `metrics(distribution)`. Un canal nuevo es una clase nueva.

### Polimorfismo en lugar de condicional (STI) · `TextEffect`, `ZoomEffect`, `BlurEffect`
- **Estado:** previsto. Entra con F4b.
- **Problema:** el render y la previsualización preguntarían por el tipo de efecto.
- **Interfaz:** `ffmpeg_filter` y `preview_style`. Un efecto nuevo es una clase nueva.

### State (ligero) · enums de `Post`, `Video` y `Distribution`
- **Estado:** aplicado el 2026-12-26 en `app/models/post.rb` (`draft` / `scheduled` / `published` + `publish!`). Previsto para `Video` (F4a) y `Distribution` (F5/F6).
- **Problema:** transiciones de estado repartidas por controladores y jobs, sin validar el estado de origen.
- **Forma:** `enum` más métodos de transición con nombre de verbo (`publish!`, `schedule!`, `mark_ready!`) que comprueban el estado de origen. Sin gemas (AASM descartada: tres máquinas pequeñas no la justifican).

### Value Object · `TimeRange`
- **Estado:** previsto. Entra con F4a · C1 (el primer recorte).
- **Problema:** validación y formato de tiempos repetidos en clips, efectos, la vista y los argumentos de ffmpeg.
- **Forma:** inicio y fin en milisegundos, inmutable, con validación (`fin > inicio`), duración y formato para ffmpeg y para la vista. Lo usan `Clip` y `Effect`.

### Efectos explícitos en jobs · `PublishDuePostsJob`, `RenderVideoJob`, `UploadVideoJob`, `PurgeVideoFilesJob`, `SyncMetricsJob`
- **Estado:** previsto. Entra con F2 (`PublishDuePostsJob`).
- **Problema:** callbacks de Active Record que disparan efectos secundarios (olor de Ruby Science).
- **Regla:** ningún `after_save`/`after_commit` publica, renderiza, sube, purga ni mide. Lo hace un job al que se llama a propósito.

