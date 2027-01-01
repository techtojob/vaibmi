# Plan · Vaibmi

**Cómo se mantiene este archivo:** cada tarea pendiente es un check `- [ ]`. Al completarse se marca `- [x]` con la fecha, y las decisiones importantes se anotan en esa línea. Este archivo es la fuente de verdad del progreso y se actualiza en el mismo cambio que completa la tarea.

Arranque: 2026-12-09. Especificación inicial del 2026-11-18 (`docs/especificacion.md`). Instrucciones para agentes en `AGENTS.md`.

---

## El riesgo real de este producto

Antes de las fases, lo que hay que tener presente en cada decisión:

1. **Lo que más tarda no depende de nosotros.** Sin la auditoría de YouTube, ningún vídeo subido por la app será público jamás, y eso no se recurre. Por eso se pide el día 1, antes de que exista código que la necesite.
2. **Casi todo lo importante es irreversible.** Una publicación en LinkedIn, un vídeo subido a un canal sin auditar, un fichero purgado. La idempotencia y «primero el estado, después el exterior» no son pulido: son la diferencia entre un fallo que se reintenta y uno que se ve en tu perfil.
3. **El circuito completo vale más que una parte brillante.** Por eso los efectos (Fase 7) van después de que el vídeo ya suba solo: lo enriquecen, no lo desbloquean.

---

## Fase 0 · Base

Al terminar: la app arranca con `docker compose up`, `/admin` pide sesión y la suite corre en verde.

- [x] Harness del proyecto — 2026-12-09. `AGENTS.md`, `docs/` (especificación en Markdown con los criterios numerados, arquitectura, calidad, testing, datos, acceso, stack, operaciones, vídeo, canales, patrones) y `.claude/` (hook de limpieza tras builds y skills `run-app` y `run-tests`). **Sin carpeta `specs/`**: los criterios viven en `docs/especificacion.md` y el progreso aquí, para no tener dos sitios que se contradigan ni un `specs/` que se confunda con el `spec/` de RSpec.
- [ ] **Pedir la auditoría de la API de YouTube.** Apuntar la fecha en `docs/canales.md`
- [ ] **Pedir el acceso a Member Post Analytics de LinkedIn.** Apuntar la fecha en `docs/canales.md`
- [x] `rails new` dentro de Docker — 2026-12-10. Ruby 4.0.10, Rails 8.1.4.1, PostgreSQL 17, Tailwind 4.3, importmap, sin minitest. Página de bienvenida en http://localhost:3000. `rails new` con `--skip` para no pisar los archivos del harness.
- [x] `Dockerfile.dev` y `compose.yaml` con `db`, `web`, `css` y `jobs` — 2026-12-10. El `Dockerfile` que genera Rails es el de producción (Kamal); el de desarrollo es `Dockerfile.dev`. Imagen de 905 MB **sin ffmpeg ni Chromium**: entran cuando una fase los use (Chromium con el primer spec de sistema con JavaScript, ffmpeg con `VideoRenderer`). Los tres builds anteriores, con ambos dentro, tumbaron la máquina virtual de Docker por falta de memoria en el equipo (ver «Memoria» en `docs/operations.md`). Solid Queue también en desarrollo, con su propia base (`vaibmi_development_queue`).
- [x] `bin/tailwindcss-poll` para el contenedor `css` (el watch no funciona en el bind mount de Windows) — 2026-12-10
- [x] RSpec, FactoryBot, shoulda-matchers, Capybara + Cuprite, WebMock y VCR, con un spec de sistema de humo en verde — 2026-12-11. `spec/support/` configurado (`:rack_test` por defecto y `:cuprite` listo para cuando entre Chromium), `root "home#show"` como base backend de portada y `spec/system/home_spec.rb` (`F1-C4`) en verde.
- [x] `config.time_zone = "Europe/Madrid"` e idioma `es` con `rails-i18n` — 2026-12-27. Textos propios en `config/locales/es.yml` y `devise.es.yml`; vistas y correo de Devise y páginas de error en español, sin maquetar (`spec/system/localization_spec.rb`).
- [x] Devise sin `registerable` y `Admin::BaseController` con `authenticate_user!` — F0-C1 (`spec/system/admin_access_spec.rb`) y F0-C2 — 2026-12-14. Devise 5.0.4 con `database_authenticatable`, `rememberable` y `validatable`. `/admin` con `Admin::DashboardController` mínimo y spec que vigila que todo `Admin::*` herede de `Admin::BaseController`. Vistas de Devise sin maquetar.
- [x] Login maquetado según el prototipo — F0-C1 y F0-C6 — 2027-01-01. Tarjeta clara `mist` sobre `black`, logo, título «Entrar al panel», enlace a recuperar contraseña, «Solo por invitación» y flash de error como `role="alert"` (`spec/system/login_design_spec.rb`). El campo compartido acepta variante clara; las vistas de recuperación de contraseña siguen sin maquetar.
- [x] Validación del login y mostrar/ocultar contraseña — F0-C1 y F0-C6 — 2027-01-01. Mensajes bajo los campos para correo vacío o inválido y contraseña vacía, mensaje genérico «La contraseña o el email son incorrectos.» debajo de la contraseña en rojo (`error`) y sin fondo, y control accesible con icono (`password-visibility`). `Users::SessionsController` valida antes de autenticar y autentica con Warden sin pasar por el flash; `spec/system/login_design_spec.rb` cubre los mensajes.
- [x] Recuperar la contraseña con `recoverable`, sin revelar qué correos tienen cuenta — F0-C5 (`spec/system/password_recovery_spec.rb`) y F0-C6 — 2026-12-16
- [x] Roles admin e invitado con Pundit, e invitar, reenviar y quitar invitados desde el panel — F0-C7 a F0-C10 (`spec/system/guest_management_spec.rb`, `spec/requests/guest_permissions_spec.rb`) — 2026-12-16. Vistas sin maquetar.
- [x] Semillas con la primera cuenta, con rol `admin`, solo en desarrollo — 2026-12-16 (`spec/system/seeds_spec.rb`)
- [ ] CI en GitHub Actions: RuboCop, Brakeman y RSpec
- [x] `.env.example` con las variables de `docs/stack.md` — 2026-12-10
- [ ] `docs/operations.md` revisado con lo que de verdad pasó al montar la base

## Fase 1 · F1 · Entradas y blog

Al terminar: ya se puede escribir y publicar a mano.

- [x] Resolver las preguntas abiertas de F1 (autoría de los posts, 404 de borradores, slug congelado) — 2026-12-26. Autoría opcional `user_id` con `on_delete: :nullify`, 404 para borradores/programados por URL y slug congelado al publicar.
- [x] `Post` con estados `draft` / `scheduled` / `published` y sus transiciones (State ligero; registrar en `docs/patterns.md`) — 2026-12-26.
- [x] CRUD de posts en `/admin` con previsualización Markdown y resaltado de código — F1-C1 — 2026-12-26 (`spec/system/admin_posts_spec.rb`, `commonmarker`).
- [x] Publicar a mano desde el panel — 2026-12-26 (`Admin::PublicationsController`).
- [x] `/blog` y `/blog/:slug` con las entradas publicadas, sin vídeo todavía — 2026-12-26 (`spec/system/blog_spec.rb`).
- [ ] El vídeo de YouTube incrustado en `/blog/:slug`, cuando exista `Video` — F1-C2
- [x] Un invitado solo edita, publica y borra sus entradas; el admin, todas — F1-C5 — 2026-12-28 (`spec/requests/admin_posts_spec.rb`, `spec/system/admin_posts_spec.rb`).
- [x] Lo no publicado no aparece ni se abre por URL — F1-C3 — 2026-12-26 (`spec/requests/blog_posts_spec.rb`, `spec/system/blog_spec.rb`).

## Fase 2 · F2 · Programación y calendario

Al terminar: se publica a una hora y se ve en el mes.

- [ ] Programar un borrador con fecha y hora futuras; calendario mensual con `simple_calendar` — F2-C1
- [ ] Reprogramar — F2-C2
- [ ] `PublishDuePostsJob` cada minuto en `config/recurring.yml`, idempotente — F2-C3
- [ ] Post con vídeo sin `youtube_id`: sigue programado y el calendario avisa — F2-C4

## Fase 3 · F3 · Grabación

Al terminar: se graban clips desde el admin.

- [ ] `Video` (uno por post) y `Clip` con `position` y `kind`
- [ ] `recorder_controller`: `getDisplayMedia` + `MediaRecorder` — F3-C1
- [ ] Direct upload del clip al parar, al final de la lista — F3-C2
- [ ] Reordenar clips — F3-C3

## Fase 4 · F4a · Montaje y render

Al terminar: se recortan, dividen, unen e insertan clips, y sale un MP4.

- [ ] `TimeRange` (Value Object; registrar en `docs/patterns.md`)
- [ ] Recortar sin tocar el fichero — F4a-C1
- [ ] Dividir compartiendo el blob — F4a-C2
- [ ] Insertar vídeos e imágenes (5 s por defecto) — F4a-C3
- [ ] `VideoRenderer` (Adapter) y `RenderVideoJob` — F4a-C4
- [ ] Fallo de ffmpeg: `failed` con el mensaje y reintento — F4a-C5

## Fase 5 · F0 conexiones + F5 · YouTube y purga

Al terminar: el vídeo sube solo y el disco queda limpio.

- [ ] `Connection` con tokens cifrados y caducidad visible — F0-C3
- [ ] Aviso de conexión caducada o a menos de 7 días; no se publica en ese canal — F0-C4
- [ ] `Youtube::Client` (Adapter) con VCR contra el canal de pruebas
- [ ] `UploadVideoJob`: privado, con título, descripción y UTM — F5-C1
- [ ] Subida reanudable y reintentos con espera creciente — F5-C2
- [ ] Comprobación de procesado y `PurgeVideoFilesJob` — F5-C3
- [ ] Limpieza diaria de huérfanos de más de 24 h — F5-C4
- [ ] El vídeo pasa a público al publicar el post — F5-C5

## Fase 6 · F6 · LinkedIn

Al terminar: cada publicación se difunde sola.

- [ ] Decidir cómo se evita el duplicado cuando la respuesta de LinkedIn se pierde (ver `docs/canales.md`)
- [ ] `Distribution` y `Channels::*` (Strategy; registrar en `docs/patterns.md`)
- [ ] `Linkedin::Client` con Faraday contra `/rest/posts`
- [ ] Publicación con introducción y enlace con UTM — F6-C1
- [ ] Contenido de tipo artículo, con tarjeta — F6-C2
- [ ] Error con motivo y reintento sin duplicar — F6-C3

## Fase 7 · F4b · Efectos

Al terminar: textos, zoom y desenfoque en el render.

- [ ] `Effect` con STI: `TextEffect`, `ZoomEffect`, `BlurEffect` (registrar en `docs/patterns.md`)
- [ ] Texto — F4b-C1
- [ ] Desenfoque, comprobado en el fichero — F4b-C2
- [ ] Zoom — F4b-C3
- [ ] Previsualización CSS aproximada — F4b-C4

## Fase 8 · F7 · Impacto

Al terminar: se ve qué canal trae impacto a cada entrada.

- [ ] Definir la fórmula de «impacto» del panel global
- [ ] Ahoy sin cookies y visitas por origen — F7-C1
- [ ] `MetricSnapshot` y `SyncMetricsJob` diario; métricas de YouTube — F7-C2
- [ ] LinkedIn: clics desde el primer día; impresiones y reacciones si llega el acceso — F7-C3
- [ ] Panel por post y panel global — F7-C4

## Despliegue

- [ ] Kamal 2 a un VPS, con volumen persistente para Active Storage y `vaibmi.com`
- [ ] Proveedor de correo (SMTP) en producción: sin él no llegan ni las recuperaciones ni las invitaciones
- [ ] Pantalla de consentimiento de Google en producción (si no, el token de refresco caduca a los 7 días)
- [ ] `docs/operations.md` con el despliegue, cuando exista
