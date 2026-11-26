# Spec 03: Pantalla de Inicio Multi-Categoría

## 1. Descripción
Mostrar un panel principal de descubrimiento con un banner destacado ("DESTACADA HOY") en la parte superior seguido de 4 carruseles horizontales de películas por categoría.

## 2. API Specification (TMDb)
- `GET /3/movie/now_playing` ("En Cines")
- `GET /3/movie/upcoming` ("Próximamente")
- `GET /3/movie/top_rated` ("Mejor Valoradas")
- `GET /3/movie/popular` ("Populares")
- Idioma por defecto: `es-ES`.

## 3. Requisitos de Domain (`Domain/`)
- `Movie`: `id`, `title`, `overview`, `posterURL`, `backdropURL`, `releaseDate`, `rating`, `releaseYear`.
- `HomeContent`: agrupa las 4 listas y expone `featuredMovie` (primera disponible en prioridad `nowPlaying → popular → topRated → upcoming`).
- `GetHomeContentUseCase`:
  - Lanza las 4 peticiones en paralelo con `async let`.
  - Tolerancia a fallos parciales: si al menos una categoría responde, muestra el contenido disponible; solo propaga error si las 4 fallan.

## 4. Requisitos de Data (`Data/`)
- `MoviesResponseDTO` y `MovieDTO` en `DTOs.swift`.
- `ImageURLBuilder` (`w500` para pósters, `w1280` para backdrops).
- `TMDBService` y `MovieRepositoryImpl`.

## 5. Requisitos de Presentation (`Presentation/Home/`)
- `HomeUiState`: `loading`, `success(HomeContent)`, `error(String)`.
- `HomeViewModel`: `loadIfNeeded()` evita recargas innecesarias al cambiar de pestaña; ignora `CancellationError`.
- `FeaturedMovieBanner`: backdrop de `500pt`, cabecera `"MOVIES AI"`, badge `"DESTACADA HOY"`, sinopsis (2 líneas) y CTA dorado `"Ver Detalle"`.
- `HomeView`: `ScrollView` + `LazyVStack` con `MovieCarousel` por categoría y `HomeSkeletonView` con `ShimmerBox`.
