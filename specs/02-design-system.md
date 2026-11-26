# Spec 02: Sistema de Diseño ("Modo Cine")

## 1. Descripción
Definir un sistema de diseño oscuro inmersivo estilo plataforma de streaming (Netflix / Disney+), consistente con el proyecto hermano de Android (`MoviesAi`), centralizando colores, componentes reutilizables y estados de carga.

## 2. Tokens Visuales (`Core/DesignSystem/AppTheme.swift`)
- Fondo base: `#0A0A0A` (`AppTheme.background`)
- Superficie: `#121212` (`AppTheme.surface`)
- Superficie elevada: `#1F1F1F` (`AppTheme.surfaceElevated`)
- Acento dorado: `#F5C518` (`AppTheme.gold`)
- Texto secundario: blanco al 60% (`AppTheme.secondaryText`)
- Radio de tarjetas: `16pt` continuo (`AppTheme.cardCornerRadius`)
- Margen horizontal estándar: `20pt` (`AppTheme.screenPadding`)

## 3. Componentes Reutilizables (`Core/DesignSystem/` y `Presentation/Common/`)
- `Shimmer.swift`: `ViewModifier` `.shimmer()` y `ShimmerBox` para esqueletos animados de carga.
- `RemoteImage.swift`: carga asíncrona con `AsyncImage`, recorte `scaledToFill` sin desbordar, `ShimmerBox` mientras descarga y SF Symbol de respaldo.
- `SectionHeader.swift`: título con barra vertical dorada (`4×24pt`) + trait `.isHeader` de accesibilidad, junto a `RatingLabel` (`★ 7.8`).
- `StateViews.swift`: `MessageStateView` y `ErrorStateView` con botón dorado "Reintentar".
- `FlowLayout.swift`: layout personalizado (`Layout` protocol) que acomoda chips en múltiples líneas.
- `MovieCardView.swift`: tarjeta `2:3` con degradado inferior, título, rating y año; `MovieLink` y `MovieGridView` (2 columnas).
