# Spec 07: Transiciones Zoom Nativas y Navegación Tipada

## 1. Descripción
Ofrecer transiciones cinemáticas fluidas estilo *Shared Element / Hero* entre las tarjetas de películas (Inicio, Buscar, Favoritos y banner destacado) y la pantalla de detalle usando las APIs nativas de SwiftUI.

## 2. Arquitectura de Navegación (`Presentation/Common/MovieRoute.swift`)
- `MovieRoute: Hashable`: encapsula `movieID: Int` y `transitionID: String?`.
- `MovieDetailViewModelFactory`: `@MainActor (Int) -> MovieDetailViewModel` inyectada desde `MainView` / `AppContainer`.
- Extensión `View.movieDetailDestination(namespace:makeViewModel:)`: registra `.navigationDestination(for: MovieRoute.self)` y aplica `.navigationTransition(.zoom(sourceID:in:))` cuando `transitionID != nil`.

## 3. Integración en Tarjetas y Pantallas
- Cada pantalla (`HomeView`, `SearchView`, `FavoritesView`) declara su propio `@Namespace`.
- `MovieLink` genera un identificador único `"\(section)-\(movie.id)"` y aplica `.matchedTransitionSource(id:in:)` para evitar colisiones cuando una misma película aparece en múltiples carruseles.
- En la sección `"Películas Similares"` dentro del detalle se pasa `namespace: nil` para usar la transición estándar de push al navegar de un detalle a otro.
