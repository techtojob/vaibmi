# Stack

Lo que trae Rails 8 por defecto más siete piezas externas: PostgreSQL, Devise, ffmpeg, simple_calendar, Ahoy, los clientes de Google y Cuprite. Lo que no está aquí se consulta antes de añadirlo (ver `AGENTS.md`, YAGNI).

## Base

- Ruby 4.0
- Rails 8.1 (la 8.2 aún está en edge)
- PostgreSQL 17
- Solid Queue (jobs y tareas recurrentes en `config/recurring.yml`), Solid Cache y Solid Cable. **Sin Redis**
- `rails-i18n`: los textos de Rails en español (errores de validación, fechas y números). La app solo tiene el idioma `es`

## Frontend

- Hotwire (Turbo + Stimulus)
- importmap (sin bundler de JS)
- Tailwind (`tailwindcss-rails`)
- ERB
- `simple_calendar` para la vista mensual
- Chartkick + Groupdate para los paneles de impacto

## Contenido

- Markdown en una columna `text`, renderizado con `commonmarker` (resaltado de código incluido)

## Vídeo

- Grabación: `getDisplayMedia` + `MediaRecorder` (WebM), en un controlador Stimulus. Sin dependencias
- Render: ffmpeg y ffprobe en la imagen Docker, envueltos en `VideoRenderer`. Sin gemas de ffmpeg (poco mantenidas; son dos comandos)
- Active Storage en disco local, con direct uploads

## Acceso y cuentas

- Devise (`database_authenticatable`, `recoverable`, `rememberable`, `validatable`). Sin `registerable` (ver `docs/permissions.md`)
- Pundit para los permisos. El rol es una columna de `User`: con dos roles fijos no compensan las tablas de `rolify`
- OmniAuth: `omniauth-google-oauth2`, `omniauth-linkedin-openid` (o la estrategia que encaje con los ámbitos de LinkedIn; se confirma al implementar F0-C3), `omniauth-rails_csrf_protection`
- Active Record Encryption para los tokens

## Canales

- YouTube: `google-apis-youtube_v3` (subida reanudable y estadísticas oficiales)
- LinkedIn: cliente propio con Faraday contra `/rest/posts`. Son 3 o 4 endpoints; una gema no compensa
- Analítica del blog: Ahoy en modo sin cookies

## Tests

- rspec-rails, factory_bot_rails, shoulda-matchers
- Capybara + Cuprite (Chromium entra en la imagen con el primer spec de sistema que necesite JavaScript; hasta entonces, `rack_test`)
- WebMock y VCR
- SimpleCov para la cobertura, sin mínimo obligatorio

## Calidad

- rubocop-rails-omakase (viene con `rails new`)
- Brakeman (viene con `rails new`)

## Infraestructura

- Docker en desarrollo: `docker compose up` levanta `db`, `web`, `css` y `jobs`. ffmpeg y Chromium entran en `Dockerfile.dev` cuando una fase los use (ver `docs/operations.md`)
- Kamal 2 a un VPS, con volumen persistente para Active Storage

## Variables de entorno

| Variable | Para qué |
|---|---|
| `DATABASE_URL` | Conexión a PostgreSQL (en compose apunta al servicio `db`) |
| `GOOGLE_CLIENT_ID` / `GOOGLE_CLIENT_SECRET` | OAuth de Google para YouTube |
| `LINKEDIN_CLIENT_ID` / `LINKEDIN_CLIENT_SECRET` | OAuth de LinkedIn |
| `APP_HOST` | Host público para los enlaces con UTM y los de los correos (`vaibmi.com`; en desarrollo `localhost:3000`) |

Las claves de Active Record Encryption van en las credenciales de Rails (`bin/rails db:encryption:init`), no en variables sueltas.
