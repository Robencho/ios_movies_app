// GetHomeContentUseCase.swift
//
// Un CASO DE USO encapsula UNA acción de negocio ("obtener el contenido del inicio").
// Los ViewModels llaman casos de uso, nunca repositorios directamente: así la lógica
// de negocio vive en un solo lugar y se puede probar de forma aislada.

import Foundation

struct GetHomeContentUseCase: Sendable {
    let repository: any MovieRepository

    /// `callAsFunction` permite invocar el caso de uso como si fuera una función:
    /// `try await getHomeContent()` en vez de `getHomeContent.execute()`.
    func callAsFunction() async throws -> HomeContent {
        // `async let` lanza las 4 peticiones EN PARALELO (como `async {}` en Kotlin).
        // Se espera su resultado más abajo con `await`.
        let repository = self.repository
        async let nowPlaying = capture { try await repository.nowPlayingMovies() }
        async let upcoming = capture { try await repository.upcomingMovies() }
        async let topRated = capture { try await repository.topRatedMovies() }
        async let popular = capture { try await repository.popularMovies() }

        let results = await [nowPlaying, upcoming, topRated, popular]

        let content = HomeContent(
            nowPlaying: (try? results[0].get()) ?? [],
            upcoming: (try? results[1].get()) ?? [],
            topRated: (try? results[2].get()) ?? [],
            popular: (try? results[3].get()) ?? []
        )

        // Tolerancia a fallos parciales: si al menos una categoría cargó, mostramos
        // lo que haya. Solo si TODAS fallaron propagamos el error.
        if content.isEmpty {
            for result in results {
                if case .failure(let error) = result { throw error }
            }
        }
        return content
    }
}

/// Ejecuta una operación y la convierte en `Result` para que un fallo no cancele
/// a las demás peticiones que corren en paralelo.
private func capture(
    _ operation: @Sendable () async throws -> [Movie]
) async -> Result<[Movie], Error> {
    do {
        return .success(try await operation())
    } catch {
        return .failure(error)
    }
}
