// GetMovieDetailUseCase.swift

import Foundation

/// Obtiene el detalle de una película combinando 4 peticiones en paralelo:
/// detalle, reparto, películas similares y videos/tráilers.
struct GetMovieDetailUseCase: Sendable {
    let repository: any MovieRepository

    func callAsFunction(id: Int) async throws -> MovieDetail {
        let repository = self.repository
        async let detail = repository.movieDetail(id: id)
        // `try?` convierte un error en `nil`: si falla alguna sección secundaria
        // (reparto, similares o tráilers), la pantalla sigue funcionando.
        async let cast = try? repository.cast(movieID: id)
        async let similar = try? repository.similarMovies(movieID: id)
        async let rawVideos = try? repository.videos(movieID: id)

        // Si el detalle falla, `try await` propaga el error al ViewModel.
        var result = try await detail
        result.cast = await cast ?? []
        result.similarMovies = await similar ?? []
        // Regla de negocio (Domain): solo videos de YouTube, priorizando tráilers oficiales.
        result.videos = (await rawVideos ?? [])
            .filter(\.isYouTube)
            .sorted { $0.priorityRank < $1.priorityRank }
        return result
    }
}
