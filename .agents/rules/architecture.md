# Reglas de Arquitectura (Clean Architecture + MVVM en iOS)

## 1. Regla de Dependencias entre Capas

La dirección de dependencias es estrictamente hacia adentro (`Presentation → Domain ← Data`):

1. **`Domain/` (Núcleo de negocio)**
   - Solo puede importar `Foundation`. Prohibido importar `SwiftUI`, `SwiftData`, `UIKit` o `WebKit`.
   - **`Models/`:** `struct` inmutables (`let`), conformando `Identifiable`, `Hashable` y `Sendable`.
   - **`Repositories/`:** Únicamente `protocol` (contratos). Sin detalles de HTTP, JSON ni SQLite.
   - **`UseCases/`:** Un caso de uso por acción de negocio. Implementar `func callAsFunction(...)` para invocación natural. Aquí viven las reglas de negocio (ej: filtrado de YouTube, orden de prioridad de tráilers, tolerancia a fallos parciales con `async let`).

2. **`Data/` (Detalles de infraestructura)**
   - **`Remote/DTOs/`:** `struct: Decodable` con propiedades opcionales (`?`) para tolerar campos ausentes en TMDb. Aprovechar `keyDecodingStrategy = .convertFromSnakeCase`.
   - **`Remote/TMDBService.swift`:** Solo declara endpoints usando `APIClient`. No transforma datos ni contiene reglas de negocio.
   - **`Mappers/`:** `extension` con `toDomain()` que convierte DTOs/Entities a modelos de `Domain` y construye URLs válidas con `ImageURLBuilder`.
   - **`Local/`:** Entidades `@Model` de SwiftData y DataSources locales (`@MainActor`).
   - **`Repositories/`:** Implementan los protocolos de `Domain`. Manejan fallbacks técnicos de infraestructura (ej: fallback de idioma `es-ES` → `en-US` en videos).

3. **`Presentation/` (Interfaz y estado)**
   - **`*ViewModel.swift`:** `@MainActor @Observable final class`. Solo importa `Foundation` y `Observation` (nunca `SwiftUI` salvo tipos estrictamente necesarios).
   - **Estado de UI:** Modelar con un `enum` exclusivo por pantalla (`loading`, `success(...)`, `error(String)`, y `idle`/`empty` si aplica). Exponer con `private(set) var state`.
   - **`*View.swift`:** Vistas SwiftUI declarativas. No hacen llamadas de red ni lógica de negocio; solo renderizan `viewModel.state` y envían intenciones al ViewModel.

4. **`App/AppContainer.swift` (Composition Root)**
   - Único lugar donde se instancian implementaciones concretas y se inyectan en UseCases y ViewModels.
   - Proveer `AppContainer.live(modelContainer:)` para producción y `AppContainer.preview` (en `Preview/PreviewData.swift`) para `#Preview`.

## 2. Concurrencia Moderna (Swift Concurrency)

- Usar `async/await` y `async let` para peticiones paralelas independientes (nunca callbacks ni Combine innecesario).
- El proyecto tiene `SWIFT_DEFAULT_ACTOR_ISOLATION = nonisolated`:
  - Marcar con `@MainActor` explícito cada `ViewModel`, `AppContainer` y DataSource de SwiftData.
  - Marcar como `Sendable` los modelos de dominio, clientes de red y protocolos de repositorios remotos.
- **Cancelación:** Siempre distinguir `CancellationError` de errores reales para no mostrar pantallas de error al cambiar de vista o cancelar una búsqueda con debounce.
- **Debounce:** Usar `Task` cancelable + `Task.sleep(for:)` (ver `SearchViewModel.swift`), verificando `guard !Task.isCancelled` antes de mutar el estado.

## 3. Reglas de SwiftData y Memoria (ARC)

- **Retener `ModelContainer`:** `ModelContext` no mantiene vivo a su `ModelContainer`. Guardar siempre `private let modelContainer: ModelContainer` en una instancia viva durante toda la app (`FavoritesLocalDataSource`).
- **Identificadores y `#Predicate`:** Evitar colisiones entre propiedades `id` propias y `PersistentModel.id`. Si una tabla local es pequeña (como favoritos), es válido filtrar en memoria o usar una propiedad con nombre distinto (`movieID`) si se crea una nueva entidad.
- **Migraciones:** No renombrar ni borrar propiedades de una entidad `@Model` existente sin considerar el impacto en datos ya guardados en el dispositivo.

## 4. Seguridad en WebKit y Red

- Toda petición debe usar **HTTPS** y `URLComponents` / `URLQueryItem` (nunca concatenar strings con parámetros sin codificar).
- Cualquier `WKWebView` embebido debe:
  - Validar y sanitizar parámetros antes de construir la URL.
  - Implementar `WKNavigationDelegate` con una lista blanca (`allowedHosts`) de dominios HTTPS permitidos.
  - Implementar `dismantleUIView` llamando a `stopLoading()`, limpiando `navigationDelegate` y cargando HTML vacío para detener audio/video al cerrar.
