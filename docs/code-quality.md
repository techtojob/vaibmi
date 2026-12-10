# Calidad de código

Basado en **Ruby Science** (thoughtbot). El objetivo no es seguir reglas por dogma, sino reconocer *code smells* pronto y aplicar la refactorización que toca antes de que la deuda se acumule. Se refactoriza siempre con los tests en verde (ver `docs/testing.md`). Las reglas que no se negocian están en `AGENTS.md`.

---

## Principios

- **Una responsabilidad por clase.** Si para describir lo que hace usas «y», probablemente sean dos.
- **Tell, Don't Ask:** pide a un objeto que haga algo, no le saques datos para decidir por él. `post.publish!`, no `post.update(status: :published, published_at: ...)` desde un controlador.
- **Ley de Demeter:** nada de `a.b.c.d`. Delega (`delegate ... to:`) lo que haga falta de más lejos.
- **Composición sobre herencia.** La única herencia prevista es la STI de efectos. Concerns: último recurso.
- **DRY y KISS con criterio:** duplicar conocimiento es deuda; duplicar código que solo *parece* igual, no.

---

## Olores y su refactorización

| Olor | Señal | Refactorización |
|---|---|---|
| **Long Method** | No cabe de un vistazo, varios niveles de indentación | Extract Method; Introduce Explaining Variable |
| **Large Class** | Modelo gordo, demasiados métodos públicos | Extract Class; Extract Value Object |
| **Feature Envy** | Un método usa más datos de otro objeto que de sí mismo | Move Method |
| **Case Statement** | El mismo `case`/`if` por tipo en varios sitios | Replace Conditional with Polymorphism (es lo que hacen los efectos y los canales) |
| **Long Parameter List** | Tres o más parámetros, sobre todo flags | Introduce Parameter Object (`TimeRange` es uno) |
| **Primitive Obsession** | Pares `start_ms`/`end_ms` validados en varios sitios | Extract Value Object |
| **Duplicated Code** | La misma lógica copiada | Extract Method/Class; Extract Partial en vistas |
| **Callback** | `after_save` que dispara un job, una llamada externa o toca otro modelo | Mover el efecto a un job explícito |
| **Uncommunicative Name** | `data`, `tmp`, `process`, abreviaturas | Renombrar: el nombre dice el qué, no el cómo |
| **Shotgun Surgery** | Un cambio obliga a tocar muchos archivos | Reunir lo disperso en una clase |
| **Comentario que explica el cómo** | Parafrasea el código | Extract Method con buen nombre; el comentario se queda solo para el porqué |

---

## Lo específico de Vaibmi

- **Nadie llama a YouTube, a LinkedIn ni a ffmpeg directamente.** Van detrás de su adaptador (`Youtube::Client`, `Linkedin::Client`, `VideoRenderer`) con la interfaz que necesita el dominio, no la que expone el proveedor. Es lo que hace que los tests no dependan de la red ni del binario.
- **ffmpeg se invoca con un array de argumentos, nunca con una cadena interpolada.** Los textos de `TextEffect` los escribe el autor y acaban en la línea de comandos: escaparlos es obligatorio y tiene spec.
- **Si un método publica, sube o borra algo fuera de la base de datos, su nombre lo dice.** Nada de `save` que por dentro sube un vídeo.
- **Todo lo que vuelve de fuera se valida.** Una respuesta de YouTube o LinkedIn es entrada no confiable hasta que se comprueba.
- **Los tiempos son `TimeRange`.** Si aparece un `start_ms` suelto en un método nuevo, es Primitive Obsession.

---

## Cuándo NO refactorizar

- Sin tests que cubran lo que vas a mover: primero el test.
- «Por si acaso» se reusa algún día: la abstracción especulativa es otra deuda.
- A mitad de una tarea: termínala, ponla en verde y entonces refactoriza.
