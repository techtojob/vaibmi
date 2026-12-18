# Handoff de diseño · prototipo de Vaibmi

**Fecha:** 2026-12-18 · **Prototipo:** `docs/prototipo/index.html` (se abre con doble clic, sin Docker ni servidor)

Este documento explica qué hay en el prototipo, qué se puede maquetar ya y qué hay que decidir antes de escribir código. Se lee junto a `docs/design-system.md`, `docs/especificacion.md` y `AGENTS.md`, que siguen mandando.

---

## 1. Antes de escribir código

El prototipo va por delante de la especificación. Tres cosas no se pueden empezar hasta que estén decididas y escritas en su documento:

1. **«Apariencia» y «Portada» en el admin son funcionalidad nueva.** Ninguna está en `docs/especificacion.md` ni en `docs/PLAN.md`. Según `AGENTS.md`, si algo cambia el comportamiento, primero se cambia la especificación. Este handoff propone sus criterios en el apartado 8. Hasta que estén aprobados y numerados, **no se escribe código de estas dos secciones**: ni migraciones, ni columnas «preparadas».
2. **Hay que cambiar `docs/design-system.md`** para que dé por buenas cuatro decisiones del prototipo:
   - Paletas intercambiables: el sistema pasa de 5 colores fijos a varias paletas con los mismos papeles.
   - Dos tokens nuevos: `on-wine` (texto sobre el acento; en Lucas y Paula el acento es claro y el texto va oscuro) y `dot` (el punto del titular, que estaba «por decidir»).
   - Una excepción a «sin `outline-*`» solo para el foco de teclado (`focus-visible:`). Sin ella, quien navega con teclado no sabe dónde está, que es un requisito de accesibilidad, no un adorno.
   - Qué paleta va por defecto. El prototipo arranca en Henry y el sistema actual es la que el prototipo llama Marcos. **Se propone Marcos** mientras no se decida otra cosa.
3. **Las fuentes siguen sin decidir.** El prototipo solo ofrece fuentes del sistema para comparar, así que no se fija ninguna.

Todo lo demás (pantallas, componentes y estados) se puede maquetar ya sobre la paleta por defecto.

---

## 2. Qué es referencia y qué no

| En el prototipo | En la app |
|---|---|
| Panel negro de la derecha («Diseño de Vaibmi»: deshacer, presets, sliders, copiar tokens) | **No se construye.** Es una herramienta para decidir el diseño entre todos |
| Pantallas: portada, blog, entrada, login, panel, calendario, invitados, portada (admin) y apariencia | Referencia visual y de comportamiento |
| Textos, fechas, métricas y entradas | **Datos de ejemplo.** En la app salen de la base de datos |
| Vídeo, Impacto, Conexiones y Nueva entrada | Sin maquetar: solo muestran un aviso |

El prototipo usa estilos en línea y CSS a mano porque es un solo HTML. **En la app todo va con Tailwind y sin estilos en línea**, como pide `design-system.md`.

---

## 3. Tokens

### Papeles

Todas las paletas rellenan los mismos papeles. Se mantienen los nombres de `design-system.md`, aunque en otras paletas `wine` ya no sea vino: el nombre es el papel, no el color.

| Token | Papel |
|---|---|
| `black` | Fondo principal |
| `plum` | Tarjetas y bandas de sección |
| `wine` | Acento: botón principal, estado activo, interruptor encendido |
| `on-wine` | Texto encima de `wine` (**nuevo**) |
| `mist` | Superficie clara (tarjeta destacada, campos) y texto secundario sobre fondo oscuro |
| `white` | Texto principal |
| `dot` | Punto final de los titulares (**nuevo**) |

### Paletas

Los nombres son los que puso Marcos a cada imagen de `Pictures/paletas vaibmi`. **Paula** venía sin códigos: sus colores se han sacado de la imagen y pueden no coincidir del todo con los originales.

| Token | Marcos | Henry | Lucas | Melquisedec | Paula |
|---|---|---|---|---|---|
| `black` | `#0C0C14` | `#05161A` | `#14171C` | `#394032` | `#756363` |
| `plum` | `#44142C` | `#072E33` | `#37403F` | `#534332` | `#6B7C72` |
| `wine` | `#642444` | `#0C7075` | `#818576` | `#797F3E` | `#F4BD94` |
| `on-wine` | `#FFFFFF` | `#FFFFFF` | `#14171C` | `#FFFFFF` | `#756363` |
| `mist` | `#E4E4EC` | `#6DA5C0` | `#B6B49F` | `#9F7E4A` | `#D5CECC` |
| `white` | `#FFFFFF` | `#FFFFFF` | `#FFFFFF` | `#FFFFFF` | `#FFFFFF` |
| `dot` | `#642444` | `#0F969C` | `#B6B49F` | `#9F7E4A` | `#E58B69` |

Colores de las imágenes que no tienen papel: Henry `#294D61`; Lucas `#25282D` y `#545E56`; Melquisedec `#454F2D`; Paula `#AAA4A4`.

### Contraste (WCAG 2.1, mínimo 4,5:1 para texto normal)

| Par | Marcos | Henry | Lucas | Melquisedec | Paula |
|---|---|---|---|---|---|
| `white` sobre `black` | 19,5 ✓ | 18,5 ✓ | 18,0 ✓ | 10,8 ✓ | 5,6 ✓ |
| `white` sobre `plum` | 15,2 ✓ | 14,5 ✓ | 10,7 ✓ | 9,5 ✓ | **4,4 ✗** |
| `on-wine` sobre `wine` | 11,2 ✓ | 5,8 ✓ | 4,7 ✓ | **4,3 ✗** | **3,4 ✗** |
| `mist` sobre `black` (secundario) | 15,4 ✓ | 6,9 ✓ | 8,6 ✓ | **2,8 ✗** | **3,6 ✗** |
| `mist` sobre `plum` (secundario en tarjeta) | 12,0 ✓ | 5,4 ✓ | 5,1 ✓ | **2,5 ✗** | **2,8 ✗** |
| `black` sobre `mist` | 15,4 ✓ | 6,9 ✓ | 8,6 ✓ | **2,8 ✗** | **3,6 ✗** |

**Melquisedec y Paula no aprueban tal como están:** a ninguna le queda un color lo bastante claro o lo bastante oscuro. Antes de ofrecerlas en producción, hay que añadirles un color (un claro para Melquisedec, un oscuro para Paula) o sacarlas de la lista. No se arregla bajando el umbral.

### Tailwind 4: paletas que se cambian sin recompilar

En Tailwind 4, las utilidades leen variables CSS (`bg-wine` → `var(--color-wine)`). Así que la paleta por defecto va en `@theme` y cada paleta pisa esas variables con un selector. En `app/assets/tailwind/application.css`:

```css
@import "tailwindcss";

@theme {
  /* Paleta por defecto: Marcos */
  --color-black: #0C0C14;
  --color-plum: #44142C;
  --color-wine: #642444;
  --color-on-wine: #FFFFFF;
  --color-mist: #E4E4EC;
  --color-white: #FFFFFF;
  --color-dot: #642444;
}

@layer base {
  [data-palette="henry"] {
    --color-black: #05161A; --color-plum: #072E33; --color-wine: #0C7075;
    --color-on-wine: #FFFFFF; --color-mist: #6DA5C0; --color-dot: #0F969C;
  }
  [data-palette="lucas"] {
    --color-black: #14171C; --color-plum: #37403F; --color-wine: #818576;
    --color-on-wine: #14171C; --color-mist: #B6B49F; --color-dot: #B6B49F;
  }
  /* melquisedec y paula, cuando se resuelva su contraste */
}
```

- En el layout: `<html data-palette="<%= … %>">`, con la paleta guardada. Así el blog público y el panel cambian a la vez.
- **Se usa `@theme`, no `@theme inline`**: con `inline` los valores se copian dentro de cada utilidad y el selector ya no los pisa.
- Las paletas son una lista cerrada en código, no colores libres. El admin elige un nombre, nunca escribe un hex.

---

## 4. Tipografía, formas y espacio

| Elemento | Prototipo | Tailwind |
|---|---|---|
| Titular de portada | 900, tracking −0,04em, line-height 0,95, de 2,6 a 5,4rem | `font-black tracking-tighter leading-[0.95] text-5xl md:text-7xl` |
| Titular de sección o pantalla | 900, −0,04em, de 1,6 a 2,4rem | `font-black tracking-tighter text-3xl md:text-4xl` |
| Punto del titular | `.` en `dot` | `<span class="text-dot">.</span>` al final del titular |
| Etiqueta o rótulo | mono 0,75rem, mayúsculas, espaciado 0,2em | `font-mono text-xs uppercase tracking-widest` (ya está en `design-system.md`) |
| Texto | 1rem / 1,5; entradilla 1,15rem | `text-base`, `text-lg` |
| Tarjeta | radio 1,5rem, padding 1,6rem | `rounded-3xl p-6` |
| Botón, etiqueta, nav activa | píldora | `rounded-full` |
| Contenedor | 1040px y 28px de margen lateral | `max-w-5xl mx-auto px-7` |
| Separación entre secciones | 56px | `py-14` |
| Rejilla de tarjetas | columnas de 260px como mínimo, 18px de hueco | `grid gap-4 sm:grid-cols-2 lg:grid-cols-3` |

Sigue siendo diseño plano: sin sombras, sin degradados y sin bordes. Las cosas se separan con bloques de color.

---

## 5. Pantallas y su sitio en la app

| Pantalla del prototipo | Ruta o vista | Criterio | Estado |
|---|---|---|---|
| Portada | `root "home#show"` | F1-C4 | Existe sin maquetar; módulos según el apartado 8 |
| Blog | `/blog` | F1-C2, F1-C3 | Por hacer (Fase 1) |
| Entrada | `/blog/:slug` | F1-C2 | Por hacer (Fase 1) |
| Login | Vistas de Devise (`sessions/new`) | F0-C1, F0-C5 | Existen sin maquetar |
| Panel | `admin/dashboard#show` | F7-C4 para las métricas | Existe sin maquetar; las métricas son de ejemplo hasta F7 |
| Calendario | `simple_calendar` en el admin | F2-C1, F2-C4 | Por hacer (Fase 2); el aviso «sin vídeo en YouTube» es F2-C4 |
| Invitados | `admin/guests#index` | F0-C7 a F0-C10 | Existe sin maquetar |
| Portada (admin) | Nueva | **Sin criterio** | Esperar al apartado 1 |
| Apariencia (admin) | Nueva | **Sin criterio** | Esperar al apartado 1 |

El menú lateral del prototipo lleva Panel, Entradas, Calendario, Vídeo, Impacto, Invitados, Conexiones, Portada y Apariencia. Solo se pinta lo que ya exista; nada de enlaces a pantallas que todavía no hay.

---

## 6. Componentes

Parciales ERB en `app/views/shared/` (sin gemas de componentes). Las clases son una propuesta.

| Componente | Variante | Clases | Notas |
|---|---|---|---|
| Botón | principal | `rounded-full px-6 py-3 font-bold bg-wine text-on-wine` | **Uno por pantalla** (regla de `design-system.md`) |
| Botón | secundario | `… bg-plum text-white` | |
| Botón | sobre claro | `… bg-black text-white` | Dentro de tarjetas `mist` |
| Botón | pequeño | `px-4 py-2 text-sm` | Acciones de fila: Editar, Quitar, Reenviar |
| Etiqueta (pill) | normal, acento o clara | `rounded-full px-4 py-2 font-mono text-xs uppercase tracking-widest` con `bg-plum text-white`, `bg-wine text-on-wine` o `bg-mist text-black` | Estados: Borrador (plum), Programada o Pendiente (wine), Publicada o Activa (mist) |
| Tarjeta | oscura o clara | `rounded-3xl p-6` con `bg-plum` o `bg-mist text-black` | Como mucho una clara por grupo, como acento |
| Aviso | conexión que caduca | `rounded-3xl px-6 py-4 bg-wine text-on-wine` | F0-C4. Usa el acento porque no hay colores de estado (siguen sin decidir) |
| Campo | | `rounded-full px-5 py-3 bg-white text-black` (sobre `mist`) o `bg-mist` (sobre oscuro) | Etiqueta encima, en estilo de rótulo |
| Fila de lista | | `flex items-center gap-3 rounded-full px-5 py-3 bg-plum` | Invitados y entradas recientes del panel |
| Tarjeta de métrica | | Tarjeta + rótulo + cifra `text-4xl font-black tracking-tighter` | |
| Día del calendario | normal, hoy o vacío | `rounded-2xl p-2 bg-plum`; hoy `bg-wine text-on-wine`; vacío sin fondo | Evento: píldora `bg-wine`; aviso: píldora `bg-mist text-black` con «⚠» |
| Interruptor | encendido o apagado | Pista `bg-black` / `bg-wine`, bola `bg-mist` / `bg-on-wine` | Es un `<input type="checkbox">` real con estilo; ver accesibilidad |
| Tarjeta de paleta | en uso o no | Tarjeta `bg-plum`; en uso `bg-wine text-on-wine` con la etiqueta «En uso» | Franja con los colores y su hex |

---

## 7. Estados e interacciones

| Elemento | Estado | Comportamiento |
|---|---|---|
| Botón, enlace de nav, tarjeta de entrada | Hover | `hover:brightness-125` |
| Cualquier control | Foco de teclado | `focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white` (necesita la excepción del apartado 1) |
| Botón ↑ o ↓ en los extremos | Deshabilitado | `disabled:opacity-30`, sin cursor de mano |
| Módulo apagado | | Fila al 55 % de opacidad, en su sitio |
| Elemento del menú lateral | Activo | `bg-wine text-on-wine rounded-full` |
| Filtro del blog | Seleccionado | Pasa de `bg-plum` a `bg-wine` |
| Interruptor | Cambio | La bola se desliza en 150 ms; nada se mueve con `prefers-reduced-motion` |

**Deshacer y rehacer** solo existen en el panel del prototipo, no en la app. En la app, Portada y Apariencia se guardan con un botón «Guardar» y Turbo. Se propone así: guardar al vuelo cada pulsación de tecla en la página pública no tiene sentido.

---

## 8. Portada y Apariencia: criterios propuestos

Son propuestas para que Marcos las apruebe, las cambie o las descarte, y las pase a `docs/especificacion.md` con su número. Se usa «F8» de forma provisional.

### Módulos de la portada

| Módulo | Por defecto | Qué se edita en el admin | Qué sale de los datos |
|---|---|---|---|
| Hero | Visible, 1.º | Etiqueta, titular (con saltos de línea), entradilla, texto **y URL** de dos botones | — |
| Vídeo destacado | Visible, 2.º | Rótulo, texto del botón y lado del vídeo (izquierda o derecha) | Título, etiqueta, introducción y vídeo de **la última entrada publicada con `youtube_id`** |
| Entradas recientes | Visible, 3.º | Título, texto del botón y cuántas mostrar (de 1 a 6) | Las N últimas entradas publicadas (`Post.published`) |
| Cómo funciona | Visible, 4.º | Título, y título y texto de cada uno de los 3 pasos | — |
| Canales | Oculto, 5.º | Título, texto, y texto **y URL** de los botones de YouTube y LinkedIn | — |

**El prototipo deja editar a mano el título y el texto del vídeo destacado. En la app eso sale de la entrada, no se escribe.** Las URL no estaban en el prototipo y hacen falta.

Borrador de criterios:

- **F8-C1.** Dado un admin en «Portada», cuando enciende o apaga un módulo y guarda, entonces la portada pública lo muestra u oculta.
- **F8-C2.** Dado un admin en «Portada», cuando sube o baja un módulo y guarda, entonces la portada lo muestra en ese orden.
- **F8-C3.** Dado un admin, cuando edita los textos de un módulo y guarda, entonces la portada los muestra escapados (sin HTML).
- **F8-C4.** Dado que no hay ninguna entrada publicada con vídeo, entonces el módulo «Vídeo destacado» no sale, aunque esté encendido.
- **F8-C5.** Dado que no hay módulos visibles, entonces la portada muestra solo el menú y el pie. **No** sale el aviso de admin del prototipo («La portada no tiene módulos activos»): eso es para el admin, no para el público.
- **F8-C6.** Dado un admin en «Apariencia», cuando elige una paleta y guarda, entonces el blog y el panel se ven con ella.
- **F8-C7.** Dado un invitado, cuando intenta abrir «Portada» o «Apariencia», entonces no puede (políticas de Pundit). Se propone **solo admin**, porque afecta a todo el blog.

### Límites de texto (propuesta)

| Campo | Máximo |
|---|---|
| Etiqueta o rótulo | 40 |
| Titular del hero | 80, como mucho 3 líneas |
| Entradilla o texto | 240 |
| Título de módulo | 60 |
| Texto de botón | 24 |
| Título de paso | 24 · texto de paso: 80 |

Con validación en el modelo y la longitud también en la base de datos. Los textos largos se ajustan, nunca se recortan con «…».

### Datos (decisión pendiente; lo decide quien lleve Data)

- **Paleta:** una sola fila de ajustes del blog (por ejemplo, `site_settings.palette`, `string`, `null: false`, con un check constraint contra la lista de paletas). Las conexiones ya son del blog y no de cada usuario, así que encaja con lo que hay.
- **Módulos:** tabla `home_sections` con `kind` (único), `position` (único) y `visible`. Para los textos hay dos opciones:
  - columnas por campo, que con 5 módulos de formas distintas son muchas y casi todas nulas;
  - una columna `content` JSONB por módulo, más limpia, **pero `docs/data.md` reserva JSONB solo para los efectos**. Si se elige esta, se cambia esa regla en el mismo commit.
- Las semillas crean los 5 módulos con los textos por defecto del prototipo.

---

## 9. Responsive

| Ancho | Cambios |
|---|---|
| Más de 1024px | Como en el prototipo: menú lateral de 230px y rejillas de 3 columnas |
| De 720 a 1024px | Rejillas de 2 columnas; el vídeo destacado pasa a ir encima del texto |
| Menos de 720px | El menú lateral se apila arriba (en el prototipo ocupa toda la altura; **mejor convertirlo en un menú desplegable**). Las filas de la tabla del panel van en 2 columnas y las rejillas en 1 |

Áreas táctiles de 44px como mínimo (interruptores, ↑ ↓, Editar). Los campos usan `text-base` (16px) para que iOS no haga zoom.

---

## 10. Casos límite

- **Sin entradas publicadas:** «Entradas recientes» no sale (o sale con un texto vacío; está por decidir) y «Vídeo destacado» tampoco (F8-C4).
- **Menos entradas que N:** se muestran las que haya, sin huecos.
- **Titulares largos:** se ajustan; el punto va siempre pegado a la última palabra.
- **Textos con `<`, `>` o `&`:** se ven tal cual (escapados). El prototipo ya lo hace.
- **Una paleta guardada que se quita del código:** se vuelve a la de por defecto, sin romper la página.
- **Vacíos, carga y error de los datos reales:** el prototipo no los trae. Cada pantalla los define con su criterio.

---

## 11. Accesibilidad

- **Contraste:** ver el apartado 3. Melquisedec y Paula no aprueban.
- **Foco visible** en todo control (excepción del apartado 1).
- **Interruptores:** un checkbox real con `aria-label="Mostrar <módulo>"`, nunca un `div` clicable.
- **↑ y ↓:** con `aria-label="Subir <módulo>"` y «Bajar…». Al mover, el foco sigue al mismo botón en su nueva posición (el prototipo ya lo hace).
- **Editar:** con `aria-expanded`; al abrir, el foco va al primer campo.
- **Orden de foco en el admin:** menú lateral → titular → acción principal → lista.
- **Avisos al guardar** (flash de Turbo): en una región `role="status"` para que el lector de pantalla los lea.
- **Movimiento:** desactivado con `prefers-reduced-motion`.

---

## 12. Lo que el prototipo no resuelve

- Colores de estado (error, aviso, éxito): siguen sin decidir y no se inventan.
- Fuentes concretas.
- Pantallas Vídeo (grabación y montaje), Impacto, Conexiones, el listado de entradas del admin y el editor de Markdown.
- La página 404 de borradores y programados.

---

## 13. Orden de trabajo sugerido

1. **Marcos:** decide lo del apartado 1, actualiza `design-system.md` y pasa (o descarta) los criterios F8 a la especificación y a `PLAN.md`.
2. **Frontend:** tokens en `application.css` con la paleta por defecto, parciales del apartado 6, y maquetación de login, panel e invitados, que ya existen.
3. **Testing:** un spec de sistema por criterio F8 (`it "F8-C1: …"`) antes del código.
4. **Data y backend:** cuando F8 esté aprobado, ajustes y módulos según lo que se decida en el apartado 8.
