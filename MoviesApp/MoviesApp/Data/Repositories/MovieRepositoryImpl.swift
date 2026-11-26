// MovieRepositoryImpl.swift
//
// IMPLEMENTACIÓN del contrato `MovieRepository` (definido en Domain).
// Pide los datos a la API (TMDBService) y los transforma a modelos de Domain.

import Foundation

struct MovieRepositoryImpl: MovieRepository {
    let service: TMDBService

    func nowPlayingMovies() async throws -> [Movie] {
        try await service.nowPlaying().toDomain()
    }

    func upcomingMovies() async throws -> [Movie] {
        try await service.upcoming().toDomain()
    }

    func topRatedMovies() async throws -> [Movie] {
        try await service.topRated().toDomain()
    }

    func popularMovies() async throws -> [Movie] {
        try await service.popular().toDomain()
    }

    func searchMovies(query: String) async throws -> [Movie] {
        try await service.search(query: query).toDomain()
    }

    func movieDetail(id: Int) async throws -> MovieDetail {
        try await service.movieDetail(id: id).toDomain()
    }

    func cast(movieID: Int) async throws -> [CastMember] {
        try await service.credits(movieID: movieID).toDomain()
    }

    func similarMovies(movieID: Int) async throws -> [Movie] {
        try await service.similar(movieID: movieID).toDomain()
    }

    func videos(movieID: Int) async throws -> [MovieVideo] {
        // 1. Primero pedimos los videos en el idioma por defecto (`es-ES`).
        let spanishVideos = try await service.videos(movieID: movieID).toDomain()
        // Si ya hay al menos un video de YouTube en español, devolvemos esa lista.
        if spanishVideos.contains(where: \.isYouTube) {
            return spanishVideos
        }
        // 2. Fallback: si no hay videos en español, pedimos en inglés (`en-US`).
        return try await service.videos(movieID: movieID, language: "en-US").toDomain()
    }
}
