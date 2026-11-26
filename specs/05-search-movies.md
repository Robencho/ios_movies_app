# Spec 05: Búsqueda de Películas en Tiempo Real

## 1. Descripción
Permitir buscar películas por título en tiempo real desde la pestaña "Buscar", aplicando *debounce* para evitar peticiones excesivas a TMDb mientras el usuario escribe.

## 2. API Specification (TMDb)
- **Endpoint:** `GET /3/search/movie`
- **Query Params:** `query`, `page` (default `1`), `language` (`es-ES`).

## 3. Requisitos de Domain (`Domain/`)
- `MovieRepository.searchMovies(query: String) async throws -> [Movie]`
- `SearchMoviesUseCase`

## 4. Requisitos de Data (`Data/`)
- `TMDBService.search(query:page:)` con `URLQueryItem` (codificación segura de espacios y acentos).
- Implementación en `MovieRepositoryImpl`.

## 5. Requisitos de Presentation (`Presentation/Search/`)
- `SearchUiState`: `idle`, `loading`, `success([Movie])`, `empty`, `error(String)`.
- `SearchViewModel`:
  - Propiedad `query` enlazada vía `@Bindable`.
  - Debounce de **400 ms** usando `Task` cancelable + `Task.sleep(for: .milliseconds(400))`.
  - Si el texto queda vacío (tras `trimmingCharacters`), vuelve inmediatamente a `.idle`.
  - Verifica `!Task.isCancelled` e ignora `CancellationError` para descartar respuestas obsoletas.
- `SearchView`:
  - Campo de búsqueda estilizado con lupa dorada y botón rápido para limpiar texto.
  - Cuadrícula de 2 columnas (`MovieGridView`) con `.scrollDismissesKeyboard(.interactively)`.
  - Esqueleto `SearchSkeleton` (6 tarjetas shimmer), estado inicial, estado vacío y error con reintento.
