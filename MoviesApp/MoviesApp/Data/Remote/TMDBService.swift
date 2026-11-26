// TMDBService.swift
//
// Define los ENDPOINTS de TMDb (equivalente a la interface `TmdbApiService` de
// Retrofit). Devuelve DTOs sin transformar; el repositorio se encarga de mapearlos.

import Foundation

struct TMDBService: Sendable {
    let client: APIClient

    func nowPlaying() async throws -> MoviesResponseDTO {
        try await client.get("movie/now_playing")
    }

    func upcoming() async throws -> MoviesResponseDTO {
        try await client.get("movie/upcoming")
    }

    func topRated() async throws -> MoviesResponseDTO {
        try await client.get("movie/top_rated")
    }

    func popular(page: Int = 1) async throws -> MoviesResponseDTO {
        try await client.get("movie/popular", queryItems: [
            URLQueryItem(name: "page", value: String(page))
        ])
    }

    func search(query: String, page: Int = 1) async throws -> MoviesResponseDTO {
        // URLQueryItem codifica automáticamente espacios y caracteres especiales.
        try await client.get("search/movie", queryItems: [
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "page", value: String(page))
        ])
    }

    func movieDetail(id: Int) async throws -> MovieDetailDTO {
        try await client.get("movie/\(id)")
    }

    func credits(movieID: Int) async throws -> CreditsResponseDTO {
        try await client.get("movie/\(movieID)/credits")
    }

    func similar(movieID: Int) async throws -> MoviesResponseDTO {
        try await client.get("movie/\(movieID)/similar")
    }

    /// Obtiene los videos (tráilers, teasers...) de una película.
    /// Permite pasar `language` (ej: `"en-US"`) para el fallback cuando no hay en español.
    func videos(movieID: Int, language: String? = nil) async throws -> VideosResponseDTO {
        try await client.get("movie/\(movieID)/videos", language: language)
    }
}
