// MovieDetail.swift

import Foundation

/// Información completa de una película (pantalla de detalle).
struct MovieDetail: Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let overview: String
    let posterURL: URL?
    let backdropURL: URL?
    let releaseDate: String
    let rating: Double
    /// Duración en minutos (0 si se desconoce).
    let runtime: Int
    let genres: [String]
    /// `var` con valor por defecto: el caso de uso los completa después de pedirlos
    /// a la API por separado.
    var cast: [CastMember] = []
    var similarMovies: [Movie] = []
    var videos: [MovieVideo] = []

    /// Tráiler principal (el primero tras ordenar por prioridad).
    var primaryTrailer: MovieVideo? { videos.first }

    /// Versión resumida; la necesitamos para guardar la película en favoritos.
    var summary: Movie {
        Movie(
            id: id,
            title: title,
            overview: overview,
            posterURL: posterURL,
            backdropURL: backdropURL,
            releaseDate: releaseDate,
            rating: rating
        )
    }
}
