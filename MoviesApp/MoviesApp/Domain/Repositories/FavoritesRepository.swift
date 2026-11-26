// FavoritesRepository.swift

import Foundation

/// Contrato para gestionar películas favoritas (persistencia local).
///
/// `@MainActor`: SwiftData's `ModelContext` principal debe usarse en el hilo principal.
/// Al marcar el protocolo, todas sus implementaciones se ejecutan allí.
@MainActor
protocol FavoritesRepository {
    /// Favoritos ordenados del más reciente al más antiguo.
    func favoriteMovies() async throws -> [Movie]
    func isFavorite(movieID: Int) async throws -> Bool
    /// Agrega o quita la película. Devuelve `true` si quedó como favorita.
    func toggleFavorite(_ movie: Movie) async throws -> Bool
}
