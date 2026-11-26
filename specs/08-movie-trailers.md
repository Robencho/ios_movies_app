# Spec 08: Tráilers de Películas y Reproductor Modal

## 1. Descripción
Obtener y mostrar tráilers y avances oficiales de YouTube dentro de `MovieDetailView`, con un botón principal "Ver Tráiler", un carrusel horizontal de miniaturas 16:9 y un modal oscuro con reproductor `WKWebView` seguro y opción de abrir en la app de YouTube.

## 2. API Specification (TMDb)
- **Endpoint:** `GET /3/movie/{movie_id}/videos`
- **Idioma y Fallback:** consulta primero con `language = "es-ES"`. Si no devuelve videos de YouTube, realiza automáticamente una segunda petición con `language = "en-US"`.

## 3. Requisitos de Domain (`Domain/`)
- `MovieVideo` (`Identifiable`, `Hashable`, `Sendable`): `id`, `key`, `name`, `site`, `type`, `isOfficial`, `isYouTube`, `thumbnailURL` (`hqdefault.jpg`), `youtubeURL` y `priorityRank` (prioriza tráilers oficiales > tráilers > teasers oficiales > teasers > otros).
- `MovieDetail`: añade `videos: [MovieVideo]` y `primaryTrailer: MovieVideo?`.
- `GetMovieDetailUseCase`: solicita videos en paralelo con `async let`, filtra por `isYouTube` y ordena por `priorityRank`.

## 4. Requisitos de Data (`Data/`)
- `VideosResponseDTO` y `VideoDTO` en `DTOs.swift`.
- `TMDBService.videos(movieID:language:)` aprovechando el parámetro `language` opcional de `APIClient`.
- Lógica de fallback `es-ES` → `en-US` en `MovieRepositoryImpl.videos(movieID:)`.

## 5. Requisitos de Presentation (`Presentation/Detail/`)
- `MovieDetailView`:
  - Botón dorado principal `"Ver Tráiler"` bajo la cabecera si existe `primaryTrailer`.
  - Sección `"Tráilers y Avances"` con tarjetas `16:9` (`TrailerCardView`), miniatura de YouTube, botón Play translúcido (`.ultraThinMaterial`) y título.
  - Presentación del reproductor mediante `.sheet(item: $selectedVideo)`.
- `TrailerPlayerSheet`:
  - Modal oscuro con cabecera (tipo/oficial, título y botón cerrar), reproductor `16:9` y botón `"Abrir en YouTube"` (`@Environment(\.openURL)`).
  - `YouTubePlayerView` (`UIViewRepresentable` con `WKWebView`):
    - Valida caracteres permitidos en `videoKey` y envía cabecera `Referer` hacia `youtube-nocookie.com`.
    - `WKNavigationDelegate` restringe navegaciones únicamente a hosts HTTPS de YouTube.
    - `dismantleUIView` detiene la carga, libera el delegado y carga HTML vacío para cortar el audio/video al cerrar el modal.
