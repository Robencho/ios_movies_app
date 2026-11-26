// FavoritesUseCases.swift
//
// Casos de uso de favoritos. Son pequeños a propósito: cada uno hace UNA cosa
// (principio de responsabilidad única).

import Foundation

struct GetFavoriteMoviesUseCase {
    let repository: any FavoritesRepository

    @MainActor
    func callAsFunction() async throws -> [Movie] {
        try await repository.favoriteMovies()
    }
}

struct IsFavoriteUseCase {
    let repository: any FavoritesRepository

    @MainActor
    func callAsFunction(movieID: Int) async throws -> Bool {
        try await repository.isFavorite(movieID: movieID)
    }
}

struct ToggleFavoriteUseCase {
    let repository: any FavoritesRepository

    /// Devuelve el nuevo estado: `true` si ahora es favorita.
    @MainActor
    func callAsFunction(movie: Movie) async throws -> Bool {
        try await repository.toggleFavorite(movie)
    }
}
