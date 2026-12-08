# Manga Reader

Lector de manga multiplataforma (iOS, Android, web y escritorio) hecho en Flutter.
El diseño de referencia está en el canvas de Claude "Manga Reader".

## Cómo empezar

```bash
# 1. Generar las carpetas de cada plataforma (no toca lib/ ni test/)
flutter create . --project-name manga_reader --platforms=android,ios,web,windows,macos,linux

# 2. Ejecutar
flutter run

# 3. Verificar antes de cada commit
dart run tool/check_rules.dart
flutter analyze
flutter test
```

## Estructura

```
lib/
  base/      Fundamento compartido. Solo dos archivos y casi nunca cambian.
    style.dart       Colores, tamaños, radios, espacios y tipografía (design tokens)
    pressable.dart   Comportamiento de toque (encoger al presionar, semántica)
  blocks/    Building blocks. Un archivo = un componente independiente.
  screens/   Pantallas. Solo componen bloques.
  data/      Datos (por ahora, de ejemplo).
  app.dart   Raíz: tema, color principal y navegación entre pantallas.
tool/
  check_rules.dart   Verifica automáticamente las reglas de abajo.
```

No hay capas (ni repositorios, ni servicios, ni casos de uso). Hay **bloques** y **pantallas que los componen**.

## Reglas del proyecto

1. **Un bloque = un archivo = un componente.** Si necesita una clase de datos propia (por ejemplo `GroupRow`), vive en el mismo archivo.
2. **Un bloque solo importa Flutter y `lib/base/`.** Nunca otro bloque, una pantalla, `data/` ni `app.dart`. Así se puede cambiar, reemplazar o borrar sin romper otros bloques.
3. **Un bloque no tiene lógica de negocio.** Recibe datos y avisa con callbacks (`onTap`, `onChanged`). No sabe qué es un manga ni dónde se guarda.
4. **Todo lo visual sale de `Style`.** Ningún bloque escribe colores, radios o tamaños sueltos; los toma de `Style.of(context)`. Cambiar el estilo de la app = cambiar `base/style.dart`.
5. **Un bloque funciona solo.** Si no hay `Style` arriba, usa el estilo claro por defecto. Se puede probar aislado.
6. **Las pantallas no se conocen entre sí.** La navegación se decide en `app.dart` y llega a cada pantalla como callbacks.
7. **Sin paquetes externos.** Solo Flutter. Si uno se vuelve imprescindible (por ejemplo, para leer PDF), se aísla en **un solo bloque** que lo envuelve, y se anota aquí abajo. Si mañana se cambia el paquete, solo cambia ese bloque.
8. **Todo bloque nuevo se agrega al catálogo** (`screens/catalog_screen.dart`) para revisarlo sin navegar la app.
9. **Accesible por defecto:** áreas táctiles de 44 px como mínimo, `semanticLabel` en botones con solo icono, contraste suficiente (el texto sobre el color principal se elige solo: negro o blanco).

### Cambiar algo sin romper el proyecto

| Quiero cambiar…                   | Toco solo…                          |
|-----------------------------------|-------------------------------------|
| Un color, radio, tamaño o fuente  | `lib/base/style.dart`               |
| Cómo se ve o se comporta un bloque| Su archivo en `lib/blocks/`         |
| Qué bloques usa una pantalla      | Su archivo en `lib/screens/`        |
| La navegación o las pestañas      | `lib/app.dart`                      |

## Bloques disponibles

| Bloque            | Para qué                                         |
|-------------------|--------------------------------------------------|
| `Surface`         | Panel plano con línea fina                       |
| `BlockButton`     | Botón con texto: primario, secundario o de texto |
| `CircleIconButton`| Botón redondo solo con icono                     |
| `Segmented`       | Elegir una opción entre 2–4                      |
| `ChipBar`         | Filtros horizontales                             |
| `SearchField`     | Campo de búsqueda                                |
| `FloatingTabBar`  | Barra inferior flotante de iconos                |
| `GroupedList`     | Lista agrupada (ajustes, capítulos)              |
| `SectionLabel`    | Título pequeño de sección                        |
| `LargeTitle`      | Título grande de pantalla                        |
| `CoverCard`       | Portada con título                               |
| `ProgressLine`    | Barra de progreso (normal o invertida)           |
| `SwatchPicker`    | Selector de color                                |
| `PageThumb`       | Miniatura de página numerada                     |
| `Notice`          | Aviso breve                                      |
| `EdgeFade`        | Atenuar contenido bajo las barras                |
| `Hideable`        | Mostrar/ocultar controles flotantes              |

## Paquetes externos aprobados

Ninguno por ahora.
