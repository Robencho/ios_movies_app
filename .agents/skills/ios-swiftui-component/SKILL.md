---
name: ios-swiftui-component
description: >-
  Guides building reusable Cinema Dark Mode SwiftUI views, skeletons, or
  UIViewRepresentable bridges (such as WKWebView) following MoviesApp's design
  system, accessibility, and preview standards. Use when creating or refactoring
  UI components in Core/DesignSystem or Presentation.
---

# Crear Componentes SwiftUI ("Modo Cine")

Procedimiento para diseñar o refactorizar componentes visuales coherentes en `MoviesApp`.

## Pasos

1. **Revisar si ya existe una pieza reutilizable**
   - Revisa `Core/DesignSystem/` (`AppTheme`, `RemoteImage`, `Shimmer`, `SectionHeader`, `StateViews`, `FlowLayout`) y `Presentation/Common/` (`MovieCardView`, `MovieRoute`) antes de duplicar UI.

2. **Aplicar tokens de diseño**
   - Usa exclusivamente colores y métricas de `AppTheme` (`background`, `surface`, `surfaceElevated`, `gold`, `secondaryText`, `cardCornerRadius`, `screenPadding`).
   - Respeta proporciones estándar: `2:3` para pósters y `16:9` para tráilers/backdrops.

3. **Mantener el componente desacoplado**
   - Pasa modelos inmutables de `Domain` y closures de acción (`action: () -> Void`); evita acoplar subvistas al `ViewModel`.
   - Si envuelves un componente de UIKit/WebKit (`UIViewRepresentable`):
     - Protege con `#if canImport(UIKit)` e `import UIKit`.
     - Implementa `dismantleUIView` para liberar recursos y detener media.

4. **Accesibilidad, carga y `#Preview`**
   - Añade `.accessibilityLabel` en botones de solo ícono y `.accessibilityElement(children: .combine)` en tarjetas.
   - Si el componente tiene estado de carga, provee su equivalente con `ShimmerBox`.
   - Añade un `#Preview` con datos de `Preview/PreviewData.swift` y `.preferredColorScheme(.dark)`.

5. **Validar**
   - Ejecuta `swiftc -parse` sobre el archivo creado/modificado.
