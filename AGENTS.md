# AGENTS.md — MoviesApp (iOS Nativo)

Guía principal para cualquier agente de IA que trabaje en este repositorio. Léela antes de modificar código.

## 1. Contexto del proyecto

- **Qué es:** App nativa de iOS para explorar películas consumiendo la API v3 de TMDb, inspirada en el proyecto hermano de Android (`MoviesAi`).
- **Stack 100% nativo (sin librerías externas):** Swift 5, SwiftUI, Observation (`@Observable`), SwiftData, `URLSession` + `async/await`, WebKit (`WKWebView`).
- **Idioma del producto y documentación:** Interfaz, mensajes de error y comentarios educativos en **español**. Identificadores de código (clases, funciones, variables) en **inglés**.
- **Perfil del dueño del repo:** Está aprendiendo desarrollo iOS nativo. Todo código nuevo debe estar **documentado en español** explicando brevemente el *por qué* y los conceptos clave de Swift/SwiftUI/iOS.

## 2. Estructura del proyecto

```
MoviesApp/MoviesApp/
├── App/            # @main (MoviesApp), Composition Root (AppContainer), MainView (TabView)
├── Core/
│   ├── Config/     # AppConfiguration y Secrets.swift (NO subir a git)
│   ├── Networking/ # APIClient genérico y NetworkError
│   └── DesignSystem/# AppTheme, Shimmer, RemoteImage, SectionHeader, StateViews, FlowLayout
├── Domain/         # Capa pura: Models, Repositories (protocolos), UseCases
├── Data/           # Remote (DTOs, TMDBService), Local (SwiftData), Mappers, Repositories
├── Presentation/   # Pantallas (Home, Detail, Search, Favorites) y Common (Views + ViewModels)
└── Preview/        # Datos y repositorios mock para #Preview
```

## 3. Reglas no negociables

1. **Clean Architecture estricta:** `Domain` NO importa `SwiftUI`, `SwiftData`, `UIKit` ni `WebKit`. Solo `Foundation`.
2. **MVVM + Flujo de Datos Unidireccional (UDF):**
   - Cada pantalla con lógica tiene un `ViewModel` (`@MainActor @Observable final class`) que expone su estado mediante un `enum` (`loading`, `success`, `error`, etc.) con `private(set)`.
   - Los ViewModels llaman **UseCases**, nunca `TMDBService` ni `ModelContext` directamente.
3. **Inyección de dependencias manual:** Toda dependencia se inyecta por constructor y se ensambla únicamente en `App/AppContainer.swift`.
4. **Concurrencia segura:** El proyecto usa `SWIFT_DEFAULT_ACTOR_ISOLATION = nonisolated` y `SWIFT_UPCOMING_FEATURE_MEMBER_IMPORT_VISIBILITY = YES`.
   - Modelos de dominio, `APIClient`, `TMDBService`, `MovieRepository` y UseCases de red deben ser `Sendable`.
   - Todo `ViewModel` y acceso al `mainContext` de SwiftData debe estar marcado con `@MainActor`.
   - Ignorar `CancellationError` en cargas de red para no mostrar errores falsos al navegar rápido.
5. **SwiftData y ARC:** Mantener siempre una referencia fuerte a `ModelContainer` (ver `FavoritesLocalDataSource.swift`). Nunca guardar solo `modelContainer.mainContext` sin retener el contenedor.
6. **Secretos:** Nunca escribir API keys en código versionado. Usar `Core/Config/Secrets.swift` (ignorado en `.gitignore`) y mantener actualizada la plantilla `Secrets.swift.example`.
7. **Diseño consistente:** Usar siempre tokens de `AppTheme` (fondo `#0A0A0A`, superficie `#121212`, dorado `#F5C518`), modo oscuro forzado y esqueletos `ShimmerBox` en cargas.
8. **Previews siempre al día:** Si cambias `MovieRepository` o modelos de dominio, actualiza `Preview/PreviewData.swift` en el mismo cambio.

## 4. Guías detalladas (Rules, Skills y Specs)

- **Rules (`.agents/rules/`):**
  - Arquitectura, concurrencia y SwiftData: `.agents/rules/architecture.md`
  - Diseño UI, SwiftUI y accesibilidad: `.agents/rules/design-and-ui.md`
  - Estrategia de pruebas unitarias: `.agents/rules/testing.md`
  - Flujo de trabajo (SDD), documentación y verificación: `.agents/rules/workflow-and-docs.md`
- **Skills (`.agents/skills/`):**
  - Implementar feature con SDD: `.agents/skills/ios-sdd-feature/SKILL.md`
  - Escribir pruebas unitarias: `.agents/skills/ios-unit-testing/SKILL.md`
  - Crear componentes SwiftUI: `.agents/skills/ios-swiftui-component/SKILL.md`
- **Specs (`specs/`):**
  - Índice y plantilla SDD: `specs/README.md` y `specs/_template.md`
