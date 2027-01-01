# Design system

Oscuro, premium y seguro de sí mismo: el vino es lo que habla. Todo con Tailwind, sin estilos inline ni colores fuera de esta paleta.

## Paleta

| Token | Hex | Rol |
|---|---|---|
| `black` | `#0C0C14` | Base: fondo principal |
| `plum` | `#44142C` | Profundidad: fondos de sección y tarjetas |
| `wine` | `#642444` | Acento: botones, enlaces destacados, estados activos |
| `on-wine` | `#FFFFFF` | Texto encima de `wine` |
| `mist` | `#E4E4EC` | Superficie: tarjetas y paneles sobre fondo claro |
| `white` | `#FFFFFF` | Texto sobre oscuro y fondos claros |
| `dot` | `#642444` | Punto final de los titulares. Solo decorativo: no se usa en texto |
| `error` | `#B91C1C` | Texto de error de validación sobre superficies claras (contraste 5,1:1 sobre `mist`) |

El degradado de la referencia (negro, ciruela, vino, niebla) no se usa: el diseño es plano.

## Tailwind 4

Tailwind 4 se configura desde el CSS, no desde `tailwind.config.js`. Los tokens van en `@theme` en `app/assets/tailwind/application.css`:

```css
@import "tailwindcss";

@theme {
  --color-black: #0C0C14;
  --color-plum: #44142C;
  --color-wine: #642444;
  --color-on-wine: #FFFFFF;
  --color-mist: #E4E4EC;
  --color-white: #FFFFFF;
  --color-dot: #642444;
}
```

Eso genera `bg-wine`, `text-mist`, `bg-plum`, etc. Se pisan los colores por defecto de Tailwind con los nuestros solo en estos siete nombres; el resto de la escala de Tailwind no se usa.

## Reglas de uso

- **Contraste.** El vino y el ciruela **no se usan como texto sobre `black`**: el contraste es de ~1,7:1 y no se lee. Sobre `black` y sobre `plum`, el texto es `white` (o `mist` para secundario). `wine` sirve como **relleno** con texto `on-wine` encima (~11:1).
- **Sobre claro**, texto `black`; `wine` como texto solo en enlaces y detalles, nunca en párrafos largos.
- **`wine` es el acento y escasea**: un botón principal por pantalla. Si todo es vino, nada lo es.
- **Superficies:** el fondo tanto del panel de `/admin` como de la parte pública (portada y blog) es `black` (tema oscuro por defecto); las tarjetas, `plum` o `mist` según la pantalla.
- Esquinas muy redondeadas (formas de píldora en la referencia: `rounded-full` en botones y etiquetas, `rounded-3xl` en tarjetas). Las esquinas redondeadas se mantienen.
- **Diseño plano: sin sombras, sin degradados y sin bordes** (nada de `shadow-*`, `border-*`, `ring-*`, `outline-*` ni `bg-gradient-*`). La única excepción es el foco de teclado (`focus-visible:outline-*`): sin él, quien navega con teclado no sabe dónde está. Los elementos se separan con bloques de color y con espacio, no con líneas: una tarjeta `plum` sobre fondo `black`, un panel `mist` sobre `white`.

## Componentes

En `app/views/shared/`: `_button` (enlace con aspecto de botón) y `_nav_link`. Los botones de formulario usan `button_classes`, de `ButtonHelper`, que es donde están las variantes. Las páginas públicas usan el layout `public`, que añade el menú y el pie al común.

## Tipografía

La referencia usa un sans geométrico muy compacto en titulares, tamaño grande y peso extra negrita (`font-black`, `tracking-tighter`), y una monoespaciada pequeña en mayúsculas con espaciado ancho para etiquetas (`font-mono text-xs uppercase tracking-widest`). Las fuentes concretas están por decidir; hasta entonces, las del sistema (`font-sans`, `font-mono`).

## Por decidir

- **Colores de estado** de aviso y éxito para los estados del vídeo y las conexiones caducadas: la paleta no los trae. Hasta que se decidan, no se inventan. El error de validación sobre superficies claras sí tiene color: `error`.
- **Fuentes concretas.**

## Referencia

Origen: tablero «the palette» de MadisonInMarketing (website redesign), pasado por el autor como inspiración. Es la paleta, no el diseño: no se copia su maquetación ni su marca.
