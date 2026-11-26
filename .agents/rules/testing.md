# Reglas de Testing (Pruebas Unitarias en iOS)

## 1. Filosofía y Frameworks

- **Framework preferido:** **Swift Testing** (`import Testing`, `@Test`, `#expect`) para pruebas nuevas en Xcode 16+, o `XCTest` si se requiere compatibilidad con APIs específicas.
- **Aislamiento total:** Las pruebas unitarias NUNCA deben hacer llamadas reales a TMDb ni tocar la base de datos de producción en disco.
- **Inyección de dobles de prueba:** Aprovechar los protocolos de `Domain` (`MovieRepository`, `FavoritesRepository`) para crear `Mock` / `Stub` / `Spy` en memoria.
- **SwiftData en tests:** Si se prueba `FavoritesLocalDataSource`, usar `ModelConfiguration(isStoredInMemoryOnly: true)` y mantener una referencia fuerte al `ModelContainer` durante el test.

## 2. Qué debemos probar por capa

1. **Domain — Modelos y UseCases (prioridad alta):**
   - `GetHomeContentUseCase`:
     - Carga exitosa de las 4 categorías y selección correcta de `featuredMovie`.
     - **Tolerancia a fallos parciales:** si 1 o 3 categorías fallan pero al menos 1 responde, devuelve éxito con los datos disponibles.
     - Si las 4 categorías fallan, propaga el error.
   - `GetMovieDetailUseCase`:
     - Combina detalle, reparto, similares y videos concurrentemente.
     - Filtra únicamente videos de YouTube y los ordena por `priorityRank` (tráiler oficial primero).
     - Si fallan reparto, similares o videos, el detalle principal sigue devolviendo éxito.
     - Si falla el detalle principal, propaga el error.
   - `FavoritesUseCases`: listar, comprobar `isFavorite` y alternar estado con `toggleFavorite`.

2. **Data — Mappers y Repositorios:**
   - `MovieMapper`: manejo de campos `nil`, construcción de URLs de póster/backdrop/perfil y formato de géneros.
   - `MovieRepositoryImpl.videos(movieID:)`:
     - Si `es-ES` devuelve videos de YouTube, NO hace segunda llamada.
     - Si `es-ES` viene vacío (o sin videos de YouTube), ejecuta el fallback con `language: "en-US"`.

3. **Presentation — ViewModels (`@MainActor`):**
   - `HomeViewModel`: transición `loading → success` y `loading → error`, y comportamiento de `loadIfNeeded()`.
   - `MovieDetailViewModel`: carga de detalle + estado inicial de `isFavorite` + actualización al llamar `toggleFavorite()`.
   - `SearchViewModel`: texto vacío → `.idle`, debounce cancela búsquedas anteriores, sin resultados → `.empty`, error → `.error`.
   - `FavoritesViewModel`: lista vacía → `.empty`, con elementos → `.success`.

## 3. Convenciones de Nombres y Estructura

- Organizar los tests en un target `MoviesAppTests` espejando la estructura de carpetas (`Domain/`, `Data/`, `Presentation/`).
- Usar el patrón **Given / When / Then** (o Arrange / Act / Assert).
- Nombres descriptivos que expliquen el escenario y el resultado esperado (ej: `@Test("Fallback a en-US cuando no hay tráilers en español")`).
- Verificar siempre los casos borde: listas vacías, `nil`, errores de red y `CancellationError`.
