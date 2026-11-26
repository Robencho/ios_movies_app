// FavoriteMovieEntity.swift
//
// Entidad de persistencia local con SwiftData (equivalente a Room en Android).
// `@Model` convierte la clase en una tabla; cada propiedad es una columna.

import Foundation
import SwiftData

@Model
final class FavoriteMovieEntity {
    /// `.unique`: no puede haber dos filas con el mismo id (como PrimaryKey en Room).
    @Attribute(.unique) var id: Int
    var title: String
    var overview: String
    /// SwiftData guarda mejor `String` que `URL`, por eso guardamos el texto.
    var posterURLString: String?
    var backdropURLString: String?
    var releaseDate: String
    var rating: Double
    /// Fecha en que se agregó (para ordenar del más reciente al más antiguo).
    var addedAt: Date

    init(
        id: Int,
        title: String,
        overview: String,
        posterURLString: String?,
        backdropURLString: String?,
        releaseDate: String,
        rating: Double,
        addedAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.overview = overview
        self.posterURLString = posterURLString
        self.backdropURLString = backdropURLString
        self.releaseDate = releaseDate
        self.rating = rating
        self.addedAt = addedAt
    }
}

// MARK: - Mappers Entity ↔ Domain

extension FavoriteMovieEntity {
    convenience init(movie: Movie) {
        self.init(
            id: movie.id,
            title: movie.title,
            overview: movie.overview,
            posterURLString: movie.posterURL?.absoluteString,
            backdropURLString: movie.backdropURL?.absoluteString,
            releaseDate: movie.releaseDate,
            rating: movie.rating
        )
    }

    func toDomain() -> Movie {
        Movie(
            id: id,
            title: title,
            overview: overview,
            posterURL: posterURLString.flatMap { URL(string: $0) },
            backdropURL: backdropURLString.flatMap { URL(string: $0) },
            releaseDate: releaseDate,
            rating: rating
        )
    }
}
