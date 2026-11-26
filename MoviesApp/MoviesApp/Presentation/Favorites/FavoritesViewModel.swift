// FavoritesViewModel.swift

import Foundation
import Observation

enum FavoritesUiState: Equatable {
    case loading
    case empty
    case success([Movie])
    case error(String)
}

@MainActor
@Observable
final class FavoritesViewModel {
    private(set) var state: FavoritesUiState = .loading

    private let getFavoriteMovies: GetFavoriteMoviesUseCase

    init(getFavoriteMovies: GetFavoriteMoviesUseCase) {
        self.getFavoriteMovies = getFavoriteMovies
    }

    /// Se llama cada vez que la pestaña aparece, para reflejar los cambios hechos desde
    /// el detalle. El estado inicial `.loading` solo se ve la primera vez (después se
    /// actualiza directo, sin parpadeos).
    func refresh() async {
        do {
            let movies = try await getFavoriteMovies()
            state = movies.isEmpty ? .empty : .success(movies)
        } catch {
            state = .error(error.localizedDescription)
        }
    }
}
