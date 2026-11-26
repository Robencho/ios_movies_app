# Spec 01: Arquitectura Base y Networking (TMDb v3)

## 1. Descripción
Establecer la base arquitectónica de **MoviesApp** en iOS nativo (Clean Architecture + MVVM + Inyección de Dependencias manual) y un cliente HTTP genérico con `URLSession` + `async/await` para consumir la API v3 de TMDb sin librerías externas.

## 2. Configuración y Secretos (`Core/Config/`)
- `AppConfiguration`: centraliza `apiBaseURL` (`https://api.themoviedb.org/3`), `language` (`es-ES`) y `apiKey`.
- `Secrets.swift`: archivo local excluido en `.gitignore` que contiene `tmdbAPIKey`.
- `Secrets.swift.example`: plantilla versionada para facilitar el setup a nuevos desarrolladores.

## 3. Networking (`Core/Networking/`)
- `APIClient` (`Sendable`):
  - Método genérico `func get<Response: Decodable>(_ path: String, queryItems: [URLQueryItem] = [], language: String? = nil) async throws -> Response`.
  - Inyecta automáticamente `api_key` y `language` usando `URLComponents` y `URLQueryItem`.
  - Traduce `URLError.cancelled` a `CancellationError` para distinguir cancelaciones de fallos de red.
  - Valida códigos HTTP `200..<300` y decodifica con `JSONDecoder` + `.convertFromSnakeCase`.
- `NetworkError` (`Error`, `LocalizedError`): errores tipados (`invalidURL`, `transport`, `badStatus`, `decoding`) con mensajes claros en español.

## 4. Composition Root y Navegación Raíz (`App/`)
- `AppContainer` (`@MainActor`): único punto donde se instancian `APIClient`, `TMDBService`, repositorios, `UseCases` y fábricas de `ViewModels`.
- `MoviesApp` (`@main`): inicializa `ModelContainer` de SwiftData, construye `AppContainer.live` y fuerza `.preferredColorScheme(.dark)`.
- `MainView`: `TabView` con 3 pestañas independientes (`Inicio`, `Buscar`, `Favoritos`), cada una con su propio `NavigationStack` y `.tint(AppTheme.gold)`.
- `Preview/PreviewData.swift`: `MockMovieRepository`, `MockFavoritesRepository` y `AppContainer.preview` para previsualizar sin internet.
