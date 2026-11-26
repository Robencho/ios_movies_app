// FavoritesRepositoryImpl.swift

import Foundation

@MainActor
final class FavoritesRepositoryImpl: FavoritesRepository {
    private let localDataSource: FavoritesLocalDataSource

    init(localDataSource: FavoritesLocalDataSource) {
        self.localDataSource = localDataSource
    }

    func favoriteMovies() async throws -> [Movie] {
        try localDataSource.allFavorites().map { $0.toDomain() }
    }

    func isFavorite(movieID: Int) async throws -> Bool {
        try localDataSource.entity(id: movieID) != nil
    }

    func toggleFavorite(_ movie: Movie) async throws -> Bool {
        if let existing = try localDataSource.entity(id: movie.id) {
            try localDataSource.delete(existing)
            return false
        } else {
            try localDataSource.insert(FavoriteMovieEntity(movie: movie))
            return true
        }
    }
}
