# Acceso

Al panel se entra **por invitación**; el público solo lee. Todas las cuentas tienen el mismo acceso: sin roles ni Pundit, una matriz de permisos sería YAGNI.

## Mecanismo

- **Devise** con `database_authenticatable`, `recoverable`, `rememberable` y `validatable`. Contraseñas de 12 caracteres como mínimo.
- **Sin `registerable`**: tener cuenta es tener acceso a `/admin`, así que un registro público abriría el panel a cualquiera.
- **Invitación** (F0-C7): crea la cuenta y envía el enlace de `recoverable` para elegir contraseña. No hace falta `devise_invitable`.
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
