# Especificaciones Técnicas (SDD) — MoviesApp iOS

Este directorio contiene las especificaciones funcionales y técnicas de cada módulo de **MoviesApp** bajo la metodología **SDD (Specification-Driven Development)**.

Antes de implementar una nueva funcionalidad, crea primero su spec usando [`_template.md`](./_template.md).

## Índice de Especificaciones

| # | Especificación | Estado | Capas principales |
|:-:|:---|:---:|:---|
| 01 | [Arquitectura y Networking](./01-networking-and-architecture.md) | ✅ Implementada | `Core/`, `App/` |
| 02 | [Sistema de Diseño ("Modo Cine")](./02-design-system.md) | ✅ Implementada | `Core/DesignSystem/` |
| 03 | [Inicio Multi-Categoría](./03-home-multi-category.md) | ✅ Implementada | `Domain/`, `Data/`, `Presentation/Home/` |
| 04 | [Detalle, Reparto y Similares](./04-movie-detail-cast-similar.md) | ✅ Implementada | `Domain/`, `Data/`, `Presentation/Detail/` |
| 05 | [Búsqueda en Tiempo Real](./05-search-movies.md) | ✅ Implementada | `Domain/`, `Data/`, `Presentation/Search/` |
| 06 | [Favoritos Offline con SwiftData](./06-local-favorites-swiftdata.md) | ✅ Implementada | `Domain/`, `Data/Local/`, `Presentation/Favorites/` |
| 07 | [Transiciones Zoom Nativas](./07-zoom-transitions.md) | ✅ Implementada | `Presentation/Common/` |
| 08 | [Tráilers y Reproductor Modal](./08-movie-trailers.md) | ✅ Implementada | `Domain/`, `Data/`, `Presentation/Detail/` |
