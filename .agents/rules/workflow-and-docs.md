# Flujo de Trabajo, SDD y Estándar de Documentación

## 1. Metodología SDD (Specification-Driven Development)

Cuando se implemente una nueva funcionalidad basada en una especificación (`specs/`):

1. **Leer primero la spec completa** antes de escribir código.
2. **Planificar por capas (de adentro hacia afuera):**
   - `Domain` (Modelos → Protocolos → UseCases)
   - `Data` (DTOs → Endpoints → Mappers → Repositorios / Local)
   - `Presentation` (ViewModel → Views → Previews)
   - `App` (cableado en `AppContainer` si aplica)
3. **Mantener paridad funcional y visual** con la versión Android de referencia (`MoviesAi`), pero **siempre usando modismos nativos de iOS** (SwiftUI, NavigationStack, Sheets, SwiftData, `@Observable`, SF Symbols) en lugar de forzar patrones de Android.

## 2. Estándar de Documentación Educativa (Español)

El propietario del proyecto está aprendiendo iOS nativo, por lo que el código es también material de estudio:

- **Encabezado de archivo:** 2–4 líneas explicando el rol del archivo dentro de la arquitectura y, cuando ayude, su equivalencia en Android (ej: `WKWebView` ↔ `WebView`, `SwiftData` ↔ `Room`, `@Observable` ↔ `StateFlow`).
- **Docstrings (`///`):** Documentar tipos públicos/internos relevantes y métodos con `///` en español claro y conciso (se ven con Option+clic en Xcode).
- **Comentarios inline:** Explicar el *por qué* de decisiones técnicas o conceptos propios de Swift (`@MainActor`, `async let`, `guard let`, `Sendable`, `UIViewRepresentable`, `ARC`, `.task`, etc.), evitando comentar lo obvio.
- **No mezclar idiomas en la UI:** Todo texto visible para el usuario debe estar en español.

## 3. Higiene del Proyecto y Git

- **Archivos nuevos:** Este proyecto usa carpeta sincronizada en `project.xcproj` (`"kind": "folder", "path": "MoviesApp"`), por lo que cualquier `.swift` creado dentro de `MoviesApp/MoviesApp/` se incluye automáticamente en el target.
- **Secretos:** Nunca commitear `Core/Config/Secrets.swift` ni claves reales en logs, tests o comentarios. Si se agrega una nueva clave de configuración, documentarla en `Secrets.swift.example`.
- **Cero librerías innecesarias:** Priorizar siempre frameworks nativos de Apple (`Foundation`, `SwiftUI`, `SwiftData`, `Observation`, `WebKit`). Consultar antes de agregar cualquier paquete SwiftPM.

## 4. Checklist de Verificación Antes de Entregar

Antes de dar una tarea por terminada:

1. **Sintaxis y tipos:** Ejecutar `swiftc -parse` sobre todos los `.swift` del proyecto (y `swiftc -typecheck` o `xcodebuild` si Xcode completo está activo en el entorno).
2. **Compatibilidad de imports:** Confirmar que no falten imports explícitos (`Foundation`, `Observation`, `SwiftUI`, `SwiftData`, `WebKit`, `UIKit` bajo `#if canImport(UIKit)`), ya que `SWIFT_UPCOMING_FEATURE_MEMBER_IMPORT_VISIBILITY` está activo.
3. **Previews:** Verificar que `Preview/PreviewData.swift` compile con todos los cambios de protocolos y modelos.
4. **Reporte honesto:** Indicar claramente qué archivos se crearon/modificaron, qué se pudo verificar (ej: `swiftc -parse` / `typecheck` vs compilación en Xcode) y los pasos concretos para probarlo en simulador o iPhone.
