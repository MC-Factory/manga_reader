# Requisitos · Manga Reader

Fuente de verdad del avance del proyecto. Se actualiza en el mismo commit que implementa cada requerimiento.

## Cómo se trabaja

1. **Plan:** se escribe el requerimiento aquí (qué, criterios, archivos, verificación).
2. **Aprobación:** nada se implementa sin el "ok".
3. **Implementación:** solo lo de ese requerimiento.
4. **Verificación:** `dart run tool/check_rules.dart`, `flutter analyze`, `flutter test` y prueba en la app.
5. **Commit:** uno por requerimiento, con el número en el mensaje (`R1: puente Rust aislado`). Se marcan las casillas y el estado.

**Estados:** ⚪ Pendiente · 🟡 Plan aprobado · 🔵 En curso · 🟢 Hecho

**Regla permanente:** sin capas. Cada requerimiento agrega bloques, pantallas o un módulo aislado; los bloques solo dependen de `lib/base/`.

## Resumen

| # | Requerimiento | Estado |
|---|---|---|
| R0 | Base: estilo, bloques, Biblioteca, Configuración | 🟢 Hecho |
| R1 | Puente Rust aislado | ⚪ Pendiente (plan listo) |
| R2 | Guardado local en Rust | ⚪ Pendiente |
| R3 | Crear y editar manga | ⚪ Pendiente |
| R4 | Vista del manga y lista de capítulos | ⚪ Pendiente |
| R5 | Crear capítulo desde imágenes o carpeta | ⚪ Pendiente |
| R6 | Lector | ⚪ Pendiente |
| R7 | Importar PDF | ⚪ Pendiente |
| R8 | Imágenes a PDF | ⚪ Pendiente |
| R9 | Editar capítulo | ⚪ Pendiente |
| R10 | Inicio: continuar leyendo y recientes | ⚪ Pendiente |

---

## R0 · Base
**Estado:** 🟢 Hecho · **Commit:** `c741c72`

**Qué:** estilo plano (claro/oscuro + color principal), bloques independientes, Biblioteca y Configuración funcionales, catálogo de componentes, reglas verificables.

**Criterios de aceptación**
- [x] Estilo único en `lib/base/style.dart`
- [x] 17 bloques en `lib/blocks/`, cada uno independiente
- [x] Biblioteca con búsqueda, filtros y portadas
- [x] Configuración: tema (Sistema/Claro/Oscuro) y color principal en vivo
- [x] Catálogo de componentes
- [x] `tool/check_rules.dart` verifica independencia y ausencia de paquetes
- [x] Verificado en un equipo con Flutter (`analyze`, `test`, `run`)

---

## R1 · Puente Rust aislado
**Estado:** ⚪ Pendiente (plan listo para aprobar) · **Commit:** —

**Qué:** agregar Rust con flutter_rust_bridge, encerrado en `native/` (Rust) y `lib/native/` (lo que Flutter ve). Una sola función, `engineVersion()`, para comprobar que funciona.

**Criterios de aceptación**
- [ ] `flutter run` compila Rust y Flutter sin pasos manuales extra
- [ ] Configuración › Información muestra "Motor: Rust x.y.z"
- [ ] Ningún bloque ni `lib/base/` importa `lib/native/` (regla nueva en `check_rules`)
- [ ] Sin Rust disponible (web), la app funciona y muestra "Motor: no disponible"
- [ ] flutter_rust_bridge anotado como primer paquete aprobado en `README.md`

**Archivos:** `pubspec.yaml`, `native/` (nuevo), `lib/native/engine.dart` (nuevo), `lib/screens/settings_screen.dart`, `tool/check_rules.dart`, `README.md`

**Requisito en el equipo:** Rust (`winget install Rustlang.Rustup`)

**Verificación:** pruebas existentes + una prueba nueva del caso sin Rust.

---

## R2 · Guardado local en Rust
**Estado:** ⚪ Pendiente

**Qué:** Rust guarda mangas, capítulos y preferencias en el dispositivo.

**Resultado visible:** el tema y el color principal se mantienen al reiniciar la app.

---

## R3 · Crear y editar manga
**Estado:** ⚪ Pendiente

**Qué:** pestaña Crear con dos opciones: *Crear manga* (nombre y portada) y *Editar manga*.

**Resultado visible:** el manga aparece en la Biblioteca y persiste.

---

## R4 · Vista del manga y lista de capítulos
**Estado:** ⚪ Pendiente

**Qué:** entrar a un manga, ver sus capítulos (leídos, actual), botón *Crear capítulo* y acceso a *Editar manga*.

---

## R5 · Crear capítulo desde imágenes o carpeta
**Estado:** ⚪ Pendiente

**Qué:** elegir imágenes o una carpeta, ordenar páginas (inicio, final, mover, quitar, invertir, por nombre), número y título del capítulo.

---

## R6 · Lector
**Estado:** ⚪ Pendiente

**Qué:** página a pantalla completa, un toque muestra u oculta controles, modos Manga, Occidental y Scroll, gestos para pasar página y capítulo, barra de scroll oculta.

---

## R7 · Importar PDF
**Estado:** ⚪ Pendiente

**Qué:** Rust extrae las páginas de un PDF como imágenes para crear el capítulo con contenido real.

---

## R8 · Imágenes a PDF
**Estado:** ⚪ Pendiente

**Qué:** Rust genera el archivo PDF de un capítulo a partir de sus imágenes.

---

## R9 · Editar capítulo
**Estado:** ⚪ Pendiente

**Qué:** agregar páginas (PDF, imágenes, carpeta), reordenar, quitar y cambiar número o título de un capítulo existente.

---

## R10 · Inicio
**Estado:** ⚪ Pendiente

**Qué:** continuar leyendo (con página guardada) y recientes, con progreso persistente.
