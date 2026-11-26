// AppContainer.swift
//
// COMPOSITION ROOT: el único lugar donde se "arma" la app: se crean los repositorios,
// casos de uso y ViewModels y se conectan entre sí (Inyección de Dependencias manual).
//
// En Android usas Hilt; en iOS lo habitual es inyección por constructor sin librerías.
// Es más simple y el compilador verifica que no falte ninguna dependencia.

import SwiftData

@MainActor
final class AppContainer {
    private let movieRepository: any MovieRepository
    private let favoritesRepository: any FavoritesRepository

    init(movieRepository: any MovieRepository, favoritesRepository: any FavoritesRepository) {
        self.movieRepository = movieRepository
        self.favoritesRepository = favoritesRepository
    }

    /// Configuración real de producción: red + base de datos SwiftData.
    static func live(modelContainer: ModelContainer) -> AppContainer {
        let service = TMDBService(client: APIClient())
        let localDataSource = FavoritesLocalDataSource(modelContainer: modelContainer)
        return AppContainer(
            movieRepository: MovieRepositoryImpl(service: service),
            favoritesRepository: FavoritesRepositoryImpl(localDataSource: localDataSource)
        )
    }

    // MARK: - Fábricas de ViewModels

    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(getHomeContent: GetHomeContentUseCase(repository: movieRepository))
    }

    func makeSearchViewModel() -> SearchViewModel {
        SearchViewModel(searchMovies: SearchMoviesUseCase(repository: movieRepository))
    }

    func makeFavoritesViewModel() -> FavoritesViewModel {
        FavoritesViewModel(getFavoriteMovies: GetFavoriteMoviesUseCase(repository: favoritesRepository))
    }

    func makeMovieDetailViewModel(movieID: Int) -> MovieDetailViewModel {
        MovieDetailViewModel(
            movieID: movieID,
            getMovieDetail: GetMovieDetailUseCase(repository: movieRepository),
            isFavorite: IsFavoriteUseCase(repository: favoritesRepository),
            toggleFavorite: ToggleFavoriteUseCase(repository: favoritesRepository)
        )
    }
}
