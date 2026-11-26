// DTOs.swift
//
// CAPA DATA: DTOs (Data Transfer Objects). Reflejan EXACTAMENTE el JSON de TMDb.
// Casi todo es opcional (`?`) porque la API a veces omite campos; así la app no se
// cae al decodificar. Luego los "mappers" los convierten a modelos de Domain.
//
// Gracias a `keyDecodingStrategy = .convertFromSnakeCase` (ver APIClient),
// `poster_path` del JSON se llena en `posterPath` sin escribir CodingKeys.

import Foundation

/// Respuesta de los endpoints que devuelven listas: `{ "results": [ ... ] }`.
struct MoviesResponseDTO: Decodable {
    let results: [MovieDTO]?
}

struct MovieDTO: Decodable {
    let id: Int
    let title: String?
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let voteAverage: Double?
}

struct GenreDTO: Decodable {
    let name: String?
}

struct MovieDetailDTO: Decodable {
    let id: Int
    let title: String?
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let voteAverage: Double?
    let runtime: Int?
    let genres: [GenreDTO]?
}

struct CreditsResponseDTO: Decodable {
    let cast: [CastDTO]?
}

struct CastDTO: Decodable {
    let id: Int
    let name: String?
    let character: String?
    let profilePath: String?
}

struct VideosResponseDTO: Decodable {
    let results: [VideoDTO]?
}

struct VideoDTO: Decodable {
    let id: String
    let key: String?
    let name: String?
    let site: String?
    let type: String?
    let official: Bool?
}
