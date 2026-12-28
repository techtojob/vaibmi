# Acceso

Al panel se entra **por invitación**. Leer el blog no necesita cuenta.

| | Público | Invitado (`guest`) | Admin (`admin`) |
|---|---|---|---|
| Leer lo publicado | sí | sí | sí |
| Entrar al panel y generar contenido | no | sí | sí |
| Ver las entradas en el panel, también las no publicadas | no | todas | todas |
| Editar, publicar y borrar entradas | no | solo las suyas | todas |
| Ver, invitar y quitar invitados | no | no | sí |

## Mecanismo

- **Devise** con `database_authenticatable`, `recoverable`, `rememberable` y `validatable`. Contraseñas de 12 caracteres como mínimo.
- **Sin `registerable`**: tener cuenta es tener acceso a `/admin`, así que un registro público abriría el panel a cualquiera.
- **Pundit** decide qué puede hacer cada rol, en `app/policies/`. Una acción que la política no declara falla, y `Admin::BaseController` también si una acción no llama a `authorize`.
- **Las entradas** (F1-C5) las gobierna `PostPolicy`. Las que se quedan sin autor, al quitar a un invitado, solo las toca el admin.
- **El rol por defecto es `guest`.** Un `admin` solo se crea desde las semillas o la consola; el panel ni lo crea ni lo quita.
- **Invitación** (F0-C7): una cuenta sin contraseña. El enlace es un token firmado de Rails (`generates_token_for`) sin caducidad, que deja de valer al elegir contraseña o al quitar al invitado.
- **`config.paranoid`**: ni el login ni la recuperación revelan si un correo tiene cuenta.
- **`/admin` deniega por defecto**: todos los controladores del panel heredan de `Admin::BaseController`, que lleva `before_action :authenticate_user!`. Un controlador de admin que no herede de ahí es un fallo de seguridad, y hay spec que lo vigila.
- **El blog público no hereda de `Admin::BaseController`.** Solo expone posts `published`: la consulta pública parte de un scope (`Post.published`), nunca de `Post.all` con un filtro en la vista.
- La primera cuenta se crea con `db/seeds.rb` en desarrollo y con la consola en producción; las demás, por invitación.

## Lo público

| Ruta | Qué enseña |
|---|---|
| `/blog` | Listado de posts publicados |
| `/blog/:slug` | Un post publicado, con su vídeo de YouTube si lo tiene |
| `/up` | Health check de Rails (lo usa Kamal) |

Un borrador o un programado por URL pública devuelve 404 (se propone en F1; no se confirma que existe).

## Cuentas conectadas

- OmniAuth con Google (ámbito de YouTube) y LinkedIn (`w_member_social`, y `r_member_postAnalytics` si se concede). Con `omniauth-rails_csrf_protection`.
- Conectar una cuenta solo se puede desde `/admin`, con sesión.
- Los tokens se cifran (ver `docs/data.md`) y nunca se muestran: el panel enseña el proveedor y cuándo caduca, no el token.
