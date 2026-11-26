// PreviewData.swift
//
// Datos y repositorios FALSOS (mocks) para los `#Preview` de Xcode: permiten ver las
// pantallas sin internet y sin gastar la API. Gracias al protocolo `MovieRepository`
// (Clean Architecture) basta con inyectar otra implementación.

import Foundation
import SwiftData

extension Movie {
    static let samples: [Movie] = [
        Movie(id: 1, title: "Spider-Man: Brand New Day", overview: "Han pasado cuatro años desde los acontecimientos de No Way Home y Peter Parker vive completamente solo.", posterURL: nil, backdropURL: nil, releaseDate: "2026-07-29", rating: 8.5),
        Movie(id: 2, title: "Whalefall", overview: "Un buzo queda atrapado en el estómago de un cachalote.", posterURL: nil, backdropURL: nil, releaseDate: "2026-10-16", rating: 6.5),
        Movie(id: 3, title: "Matchbox: La película", overview: "Una aventura sobre ruedas.", posterURL: nil, backdropURL: nil, releaseDate: "2026-08-01", rating: 7.8),
        Movie(id: 4, title: "Hope", overview: "Los refuerzos se han desviado para combatir los incendios forestales.", posterURL: nil, backdropURL: nil, releaseDate: "2026-05-12", rating: 6.9)
    ]
}

extension MovieDetail {
    static let sample = MovieDetail(
        id: 1,
        title: "Spider-Man: Brand New Day",
        overview: "Han pasado cuatro años desde los acontecimientos de No Way Home, y Peter Parker ahora es un adulto que vive completamente solo.",
        posterURL: nil,
        backdropURL: nil,
        releaseDate: "2026-07-29",
        rating: 8.5,
        runtime: 145,
        genres: ["Ciencia ficción", "Acción", "Aventura"],
        cast: [
            CastMember(id: 1, name: "Tom Holland", character: "Peter Parker", profileURL: nil),
            CastMember(id: 2, name: "Zendaya", character: "MJ", profileURL: nil)
        ],
        similarMovies: Array(Movie.samples.dropFirst()),
        videos: [
            MovieVideo(id: "v1", key: "SUXWAEX2jlg", name: "Tráiler Oficial", site: "YouTube", type: "Trailer", isOfficial: true),
            MovieVideo(id: "v2", key: "dQw4w9WgXcQ", name: "Avance Teaser", site: "YouTube", type: "Teaser", isOfficial: true)
        ]
    )
}

struct MockMovieRepository: MovieRepository {
    func nowPlayingMovies() async throws -> [Movie] { Movie.samples }
    func upcomingMovies() async throws -> [Movie] { Movie.samples.reversed() }
    func topRatedMovies() async throws -> [Movie] { Movie.samples }
    func popularMovies() async throws -> [Movie] { Movie.samples.reversed() }
    func searchMovies(query: String) async throws -> [Movie] {
        Movie.samples.filter { $0.title.localizedCaseInsensitiveContains(query) }
    }
    func movieDetail(id: Int) async throws -> MovieDetail { .sample }
    func cast(movieID: Int) async throws -> [CastMember] { MovieDetail.sample.cast }
    func similarMovies(movieID: Int) async throws -> [Movie] { MovieDetail.sample.similarMovies }
    func videos(movieID: Int) async throws -> [MovieVideo] { MovieDetail.sample.videos }
}

@MainActor
final class MockFavoritesRepository: FavoritesRepository {
    private var favorites: [Movie] = []

    func favoriteMovies() async throws -> [Movie] { favorites }
    func isFavorite(movieID: Int) async throws -> Bool { favorites.contains { $0.id == movieID } }
    func toggleFavorite(_ movie: Movie) async throws -> Bool {
        if let index = favorites.firstIndex(where: { $0.id == movie.id }) {
            favorites.remove(at: index)
            return false
        }
        favorites.insert(movie, at: 0)
        return true
    }
}

extension AppContainer {
    /// Contenedor con datos falsos para previews.
    static var preview: AppContainer {
        AppContainer(movieRepository: MockMovieRepository(), favoritesRepository: MockFavoritesRepository())
    }
}
