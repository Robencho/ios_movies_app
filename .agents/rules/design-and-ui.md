# Reglas de Diseño, Sistema Visual y SwiftUI

## 1. Identidad Visual ("Modo Cine")

Respetar siempre los tokens definidos en `Core/DesignSystem/AppTheme.swift` (nunca hardcodear colores hex en las vistas):

- **Modo oscuro obligatorio:** La app usa `.preferredColorScheme(.dark)` en la raíz.
- **Paleta:**
  - Fondo principal: `AppTheme.background` (`#0A0A0A`)
  - Superficie de tarjetas/paneles: `AppTheme.surface` (`#121212`)
  - Superficie elevada (chips, botones secundarios, placeholders): `AppTheme.surfaceElevated` (`#1F1F1F`)
  - Acento principal (ratings, badges, CTAs, tab activo): `AppTheme.gold` (`#F5C518`)
  - Texto secundario: `AppTheme.secondaryText` (blanco al 60%)
- **Geometría:**
  - Radio de tarjetas: `AppTheme.cardCornerRadius` (`16pt`) con `style: .continuous`.
  - Margen horizontal estándar: `AppTheme.screenPadding` (`20pt`).
  - Pósters en proporción `2:3`; miniaturas de video/tráiler en proporción `16:9`.

## 2. Componentes Reutilizables Obligatorios

Antes de crear un componente nuevo, reutiliza los existentes en `Core/DesignSystem/` y `Presentation/Common/`:

- **Encabezados de sección:** `SectionHeader` (barrita vertical dorada + título en negrita).
- **Calificaciones:** `RatingLabel` (estrella dorada + 1 decimal con punto).
- **Imágenes remotas:** `RemoteImage` (maneja `scaledToFill` sin desbordar, `ShimmerBox` mientras carga y fallback con SF Symbol).
- **Estados de carga:** `ShimmerBox` / `.shimmer()` replicando la silueta real de la pantalla (evitar `ProgressView` genérico en pantallas completas).
- **Estados de error y vacío:** `ErrorStateView` (con botón "Reintentar") y `MessageStateView`.
- **Tarjetas y cuadrículas:** `MovieCardView`, `MovieLink`, `MovieGridView`.
- **Chips envolventes:** `FlowLayout`.

## 3. Buenas Prácticas de SwiftUI

- **Estado de vistas:**
  - `@State` para el `ViewModel` que posee la vista (inicializado con `_viewModel = State(initialValue: viewModel)`).
  - `@Bindable` dentro de `body` cuando se necesite un `Binding` (`$vm.query`) hacia un `@Observable`.
  - Mantener subvistas lo más *stateless* posible, pasando datos inmutables y closures de acción (`onSelectVideo`, etc.).
- **Carga de datos:** Usar `.task { await viewModel.loadIfNeeded() }` (se cancela automáticamente al desmontar la vista).
- **Navegación:**
  - Navegación tipada con `NavigationStack` y `.navigationDestination(for: MovieRoute.self)`.
  - Preservar el botón "Atrás" nativo de iOS para mantener el gesto de deslizar desde el borde.
  - Usar `.navigationTransition(.zoom(sourceID:in:))` + `.matchedTransitionSource` para transiciones desde tarjetas.
- **Modales:** Preferir `.sheet(item:)` con `.presentationDragIndicator(.visible)` y `.presentationBackground(AppTheme.background)`.
- **Interoperabilidad UIKit/WebKit:** Envolver vistas de UIKit (`WKWebView`, etc.) con `UIViewRepresentable` dentro de `#if canImport(UIKit)` (con `import UIKit` explícito para compatibilidad con `MemberImportVisibility`).
- **Feedback y microinteracciones:** Usar `.sensoryFeedback` en acciones importantes (como favoritos) y `.contentTransition(.symbolEffect(.replace))` en íconos que cambian de estado.

## 4. Accesibilidad y Previews

- Combinar elementos relacionados con `.accessibilityElement(children: .combine)` y añadir `.accessibilityLabel` en botones de solo ícono (cerrar, borrar búsqueda, favoritos, play).
- Marcar encabezados con `.accessibilityAddTraits(.isHeader)`.
- Mantener `#Preview` funcionando con `AppContainer.preview` y datos mock en `Preview/PreviewData.swift`, sin depender de internet.
