---
name: ios-unit-testing
description: >-
  Guides writing isolated, fast unit tests for MoviesApp (Domain UseCases, Data
  Mappers/Repositories, and @MainActor ViewModels) using Swift Testing or XCTest
  with protocol-based mocks and in-memory SwiftData. Use when adding or updating
  unit tests in MoviesApp.
---

# Escribir Pruebas Unitarias en MoviesApp

Procedimiento para crear pruebas unitarias limpias, deterministas y sin dependencias de red ni disco.

## Pasos

1. **Identificar la capa y los escenarios**
   - Consulta `.agents/rules/testing.md` para la matriz de casos críticos por capa.
   - Define escenarios con **Given / When / Then** cubriendo: caso feliz, lista vacía, campos `nil`, error de red y `CancellationError`.

2. **Crear dobles de prueba aislados**
   - Implementa `Stub`/`Spy` locales que conformen `MovieRepository` o `FavoritesRepository` (`Sendable` / `@MainActor` según corresponda).
   - Para pruebas de `FavoritesLocalDataSource`, crea el contenedor en memoria:
     ```swift
     let config = ModelConfiguration(isStoredInMemoryOnly: true)
     let container = try ModelContainer(for: FavoriteMovieEntity.self, configurations: config)
     ```
   - Mantén referencia fuerte a `container` durante toda la prueba.

3. **Escribir los tests (Swift Testing preferido)**
   - Usa `@Suite`, `@Test("descripción en español")` y `#expect(...)`.
   - Marca las suites de ViewModels con `@MainActor`.
   - Para `SearchViewModel`, verifica que el debounce cancela búsquedas previas y que consultas vacías vuelven a `.idle`.
   - Para `MovieRepositoryImpl.videos(movieID:)`, verifica que solo se llama a `en-US` cuando `es-ES` no trae videos de YouTube.

4. **Validar**
   - Ejecuta los tests con `xcodebuild test` (si Xcode está activo) o verifica compilación con `swiftc -parse`.
   - Asegúrate de que ninguna prueba toque la red real ni `Secrets.swift`.
