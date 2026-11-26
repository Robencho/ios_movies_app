# Spec 04: Detalle de Película, Reparto y Similares

## 1. Descripción
Pantalla de detalle inmersiva ("Modo Cine") que muestra información completa de la película seleccionada junto con el reparto principal y recomendaciones de películas similares navegables.

## 2. API Specification (TMDb)
- `GET /3/movie/{movie_id}` (detalle)
- `GET /3/movie/{movie_id}/credits` (reparto)
- `GET /3/movie/{movie_id}/similar` (películas similares)

## 3. Requisitos de Domain (`Domain/`)
- `CastMember`: `id`, `name`, `character`, `profileURL`.
- `MovieDetail`: `id`, `title`, `overview`, `posterURL`, `backdropURL`, `releaseDate`, `rating`, `runtime`, `genres`, `cast`, `similarMovies` y propiedad calculada `summary: Movie`.
- `GetMovieDetailUseCase`:
  - Ejecuta detalle, reparto y similares en paralelo con `async let`.
  - Si el detalle falla, propaga el error. Si reparto o similares fallan (`try?`), la pantalla sigue mostrando el detalle principal.

## 4. Requisitos de Data (`Data/`)
- `MovieDetailDTO`, `GenreDTO`, `CreditsResponseDTO`, `CastDTO`.
- `ImageURLBuilder` con tamaño `w185` para fotos de perfil del reparto.
- Mappers `toDomain()` en `MovieMapper.swift`.

## 5. Requisitos de Presentation (`Presentation/Detail/`)
- `MovieDetailUiState`: `loading`, `success(MovieDetail)`, `error(String)`.
- `MovieDetailViewModel`: carga detalle + estado de favorito; soporta `retry`.
- `MovieDetailView`:
  - Backdrop superior (`360pt`) con degradado al fondo y barra de navegación transparente conservando el botón "Atrás" nativo.
  - Póster flotante (`120×180pt`) solapado sobre el backdrop junto a título, calificación, duración (`2h 25m`) y fecha de estreno.
  - Tarjeta de superficie con chips de géneros (`FlowLayout`) y sinopsis.
  - Carrusel `"Reparto Principal"` (avatares circulares de `84pt`, nombre y personaje, hasta 20 actores).
  - Carrusel `"Películas Similares"` reutilizando `MovieLink` para navegar a otra película.
  - Esqueleto `MovieDetailSkeleton` con `ShimmerBox`.
