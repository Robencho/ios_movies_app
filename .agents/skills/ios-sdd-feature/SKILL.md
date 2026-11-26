---
name: ios-sdd-feature
description: >-
  Guides the end-to-end implementation of a new MoviesApp iOS feature from a
  specification file in specs/ using strict Clean Architecture, MVVM, Swift
  Concurrency, and Spanish educational comments. Use when implementing a new
  spec, endpoint, screen, or user flow in MoviesApp.
---

# Implementar Feature iOS con SDD (MoviesApp)

Procedimiento paso a paso para implementar una funcionalidad en `MoviesApp` respetando Clean Architecture + MVVM.

## Pasos

1. **Leer la especificación y reglas**
   - Lee completa la spec objetivo en `specs/` (si no existe, créala primero usando `specs/_template.md`).
   - Revisa `.agents/rules/architecture.md` y `.agents/rules/design-and-ui.md` si la feature introduce nuevos patrones de concurrencia, SwiftData o UI.

2. **Construir de adentro hacia afuera (por capas)**
   - **Domain (`MoviesApp/MoviesApp/Domain/`):**
     - Crea o actualiza los modelos (`struct: Identifiable, Hashable, Sendable`) usando solo `Foundation`.
     - Añade los métodos necesarios a `MovieRepository` o `FavoritesRepository`.
     - Crea o actualiza el `UseCase` con `callAsFunction(...)` colocando aquí las reglas de negocio (filtrado, ordenamiento, concurrencia con `async let`).
   - **Data (`MoviesApp/MoviesApp/Data/`):**
     - Añade DTOs (`Decodable` con campos opcionales) en `Remote/DTOs/DTOs.swift`.
     - Añade el endpoint en `Remote/TMDBService.swift`.
     - Implementa los mappers `toDomain()` en `Mappers/MovieMapper.swift`.
     - Implementa el repositorio en `Repositories/MovieRepositoryImpl.swift` (o `Local/` si requiere SwiftData; recuerda retener `ModelContainer`).
   - **Presentation (`MoviesApp/MoviesApp/Presentation/`):**
     - Crea o actualiza el `*ViewModel.swift` (`@MainActor @Observable final class`) con un `enum` de estado (`private(set)`) e ignorando `CancellationError`.
     - Crea o actualiza las vistas SwiftUI usando tokens de `AppTheme`, `ShimmerBox`, `ErrorStateView` y `RemoteImage`.
   - **Composition Root y Previews:**
     - Cablea nuevas dependencias únicamente en `App/AppContainer.swift`.
     - Actualiza `Preview/PreviewData.swift` con datos de ejemplo y métodos mock para que todos los `#Preview` compilen sin internet.

3. **Documentar para aprendizaje**
   - Añade encabezado breve y comentarios `///` en español explicando el *por qué* y conceptos clave de Swift/SwiftUI/iOS.

4. **Verificar antes de entregar**
   - Ejecuta el parseo de sintaxis de todos los archivos Swift:
     ```bash
     find MoviesApp/MoviesApp -name '*.swift' > /tmp/files.txt && swiftc -parse @/tmp/files.txt
     ```
   - Confirma imports explícitos (`Foundation`, `Observation`, `SwiftUI`, `SwiftData`, `WebKit`, `UIKit` bajo `#if canImport(UIKit)`).
   - Marca el estado de la spec en `specs/README.md`.
