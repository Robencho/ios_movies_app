// MovieDetailViewModel.swift

import Foundation
import Observation

enum MovieDetailUiState: Equatable {
    case loading
    case success(MovieDetail)
    case error(String)
}

@MainActor
@Observable
final class MovieDetailViewModel {
    private(set) var state: MovieDetailUiState = .loading
    /// Si la película actual está marcada como favorita (controla el ícono del corazón).
    private(set) var isFavorite = false

    private let movieID: Int
    private let getMovieDetail: GetMovieDetailUseCase
    private let isFavoriteUseCase: IsFavoriteUseCase
    private let toggleFavoriteUseCase: ToggleFavoriteUseCase

    init(
        movieID: Int,
        getMovieDetail: GetMovieDetailUseCase,
        isFavorite: IsFavoriteUseCase,
        toggleFavorite: ToggleFavoriteUseCase
    ) {
        self.movieID = movieID
        self.getMovieDetail = getMovieDetail
        self.isFavoriteUseCase = isFavorite
        self.toggleFavoriteUseCase = toggleFavorite
    }

    func loadIfNeeded() async {
        if case .success = state { return }
        await load()
    }

    func load() async {
        state = .loading
        do {
            let detail = try await getMovieDetail(id: movieID)
            state = .success(detail)
            // `try?`: si falla leer favoritos, simplemente asumimos "no favorita".
            isFavorite = (try? await isFavoriteUseCase(movieID: movieID)) ?? false
        } catch is CancellationError {
            // Pantalla cerrada durante la carga: no hacemos nada.
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    /// Se llama al tocar el corazón.
    func toggleFavorite() async {
        guard case .success(let detail) = state else { return }
        if let newValue = try? await toggleFavoriteUseCase(movie: detail.summary) {
            isFavorite = newValue
        }
    }
}
