# Spec XX: [Nombre de la Funcionalidad]

## 1. Descripción
[Qué problema resuelve y qué experiencia verá el usuario.]

## 2. Especificación de API / Persistencia (si aplica)
- **Endpoint:** `GET /3/...`
- **Parámetros:** `language` (`es-ES`), ...
- **Fallback / Reglas de caché:** ...

## 3. Requisitos de Domain (`Domain/`)
- **Modelos:** `...` (`Identifiable`, `Hashable`, `Sendable`)
- **Repositorio (protocolo):** `...`
- **UseCase:** `...` (reglas de negocio y concurrencia)

## 4. Requisitos de Data (`Data/`)
- **DTOs:** `...`
- **Servicio / DataSource:** `...`
- **Mappers:** `...`

## 5. Requisitos de Presentation (`Presentation/`)
- **Estado (`UiState`):** `loading`, `success(...)`, `error(String)`, ...
- **ViewModel:** `@MainActor @Observable final class ...`
- **UI SwiftUI:** componentes, esqueletos `ShimmerBox`, accesibilidad y `#Preview`.

## 6. Criterios de Aceptación y Tests
- [ ] Caso principal verificado.
- [ ] Manejo de errores y estados vacíos.
- [ ] `PreviewData.swift` actualizado.
- [ ] Pruebas unitarias cubriendo casos críticos.
