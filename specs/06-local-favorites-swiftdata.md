# Spec 06: Favoritos Offline con SwiftData

## 1. Descripción
Permitir marcar y desmarcar películas como favoritas desde la pantalla de detalle y consultarlas sin conexión en la pestaña dedicada "Favoritos", persistidas localmente con SwiftData (equivalente nativo a Room en Android).

## 2. Persistencia Local (`Data/Local/`)
- `FavoriteMovieEntity` (`@Model`):
  - `@Attribute(.unique) var id: Int`
  - `title`, `overview`, `posterURLString`, `backdropURLString`, `releaseDate`, `rating`, `addedAt: Date`
  - Mappers `convenience init(movie: Movie)` y `toDomain() -> Movie`.
- `FavoritesLocalDataSource` (`@MainActor`):
  - **Regla crítica de ARC:** retiene una referencia fuerte a `private let modelContainer: ModelContainer` y accede a `modelContainer.mainContext` para evitar que ARC libere el contenedor.
  - Consulta favoritos ordenados por `addedAt` descendente (`FetchDescriptor`).
  - `entity(id:)`, `insert(_:)`, `delete(_:)`.

## 3. Requisitos de Domain (`Domain/`)
- Protocolo `FavoritesRepository` (`@MainActor`): `favoriteMovies()`, `isFavorite(movieID:)`, `toggleFavorite(_:) -> Bool`.
- Casos de uso en `FavoritesUseCases.swift`: `GetFavoriteMoviesUseCase`, `IsFavoriteUseCase`, `ToggleFavoriteUseCase`.

## 4. Requisitos de Presentation
- `MovieDetailView`: botón de corazón en el toolbar superior derecho (`heart.fill` dorado si es favorita, `heart` blanco si no), transición `.contentTransition(.symbolEffect(.replace))` y vibración háptica `.sensoryFeedback(.success, trigger:)`.
- `FavoritesViewModel` y `FavoritesView`:
  - Estados `loading`, `empty`, `success([Movie])`, `error(String)`.
  - Encabezado `"Mis Favoritos"`, cuadrícula de 2 columnas (`MovieGridView`) y estado vacío ilustrativo (`"No tienes películas favoritas aún"`).
  - Refresca con `.task { await viewModel.refresh() }` al aparecer la vista.
