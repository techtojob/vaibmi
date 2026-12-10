# Design system

Oscuro, premium y seguro de sí mismo: el vino es lo que habla. Todo con Tailwind, sin estilos inline ni colores fuera de esta paleta.

## Paleta

| Token | Hex | Rol |
|---|---|---|
| `black` | `#0C0C14` | Base: fondo principal |
| `plum` | `#44142C` | Profundidad: fondos de sección y tarjetas |
| `wine` | `#642444` | Acento: botones, enlaces destacados, estados activos |
| `mist` | `#E4E4EC` | Superficie: tarjetas y paneles sobre fondo claro |
| `white` | `#FFFFFF` | Texto sobre oscuro y fondos claros |

El degradado de la referencia (negro, ciruela, vino, niebla) no se usa: el diseño es plano.

## Tailwind 4

Tailwind 4 se configura desde el CSS, no desde `tailwind.config.js`. Los tokens van en `@theme` en `app/assets/tailwind/application.css`:

```css
@import "tailwindcss";

@theme {
  --color-black: #0C0C14;
  --color-plum: #44142C;
  --color-wine: #642444;
  --color-mist: #E4E4EC;
  --color-white: #FFFFFF;
}
```

Eso genera `bg-wine`, `text-mist`, `bg-plum`, etc. Se pisan los colores por defecto de Tailwind con los nuestros solo en estos cinco nombres; el resto de la escala de Tailwind no se usa.

## Reglas de uso

- **Contraste.** El vino y el ciruela **no se usan como texto sobre `black`**: el contraste es de ~1,7:1 y no se lee. Sobre `black` y sobre `plum`, el texto es `white` (o `mist` para secundario). `wine` sirve como **relleno** con texto `white` encima (~11:1).
- **Sobre claro**, texto `black`; `wine` como texto solo en enlaces y detalles, nunca en párrafos largos.
- **`wine` es el acento y escasea**: un botón principal por pantalla. Si todo es vino, nada lo es.
- **Superficies:** el fondo del panel de `/admin` es `black`; las tarjetas, `plum` o `mist` según el tema de la pantalla. El blog público, a decidir (ver abajo).
- Esquinas muy redondeadas (formas de píldora en la referencia: `rounded-full` en botones y etiquetas, `rounded-3xl` en tarjetas). Las esquinas redondeadas se mantienen.
- **Diseño plano: sin sombras, sin degradados y sin bordes** (nada de `shadow-*`, `border-*`, `ring-*`, `outline-*` ni `bg-gradient-*`). Los elementos se separan con bloques de color y con espacio, no con líneas: una tarjeta `plum` sobre fondo `black`, un panel `mist` sobre `white`.

## Tipografía

La referencia usa un sans geométrico muy compacto en titulares, tamaño grande y peso extra negrita (`font-black`, `tracking-tighter`), y una monoespaciada pequeña en mayúsculas con espaciado ancho para etiquetas (`font-mono text-xs uppercase tracking-widest`). Las fuentes concretas están por decidir; hasta entonces, las del sistema (`font-sans`, `font-mono`).

## Por decidir

- **Tema del blog público:** ¿oscuro como la referencia o claro (`white` y `mist`) para leer código y texto largo? El Markdown con bloques de código se lee bien en oscuro, pero la lectura larga suele pedir claro.
- **Magenta del punto del titular:** la referencia lleva un punto magenta (~`#B0006E`) que no está en la paleta de cinco colores. Si se quiere, se añade como sexto token; si no, el punto va en `wine`.
- **Colores de estado** (error, aviso, éxito) para los estados del vídeo y las conexiones caducadas: la paleta no los trae. Hasta que se decidan, no se inventan.
- **Fuentes concretas.**

## Referencia

Origen: tablero «the palette» de MadisonInMarketing (website redesign), pasado por el autor como inspiración. Es la paleta, no el diseño: no se copia su maquetación ni su marca.
