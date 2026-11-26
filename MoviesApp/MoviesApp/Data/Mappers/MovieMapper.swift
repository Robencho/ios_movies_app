// MovieMapper.swift
//
// Mappers: convierten objetos entre capas (DTO → Domain, Entity ↔ Domain).
// Se escriben como `extension`: añaden métodos a tipos existentes sin modificarlos.

import Foundation

extension MovieDTO {
    func toDomain() -> Movie {
        Movie(
            id: id,
            title: title ?? "",
            overview: overview ?? "",
            posterURL: ImageURLBuilder.url(path: posterPath, size: .poster),
            backdropURL: ImageURLBuilder.url(path: backdropPath, size: .backdrop),
            releaseDate: releaseDate ?? "",
            rating: voteAverage ?? 0
        )
    }
}

extension MoviesResponseDTO {
    func toDomain() -> [Movie] {
        (results ?? []).map { $0.toDomain() }
    }
}

extension MovieDetailDTO {
    func toDomain() -> MovieDetail {
        MovieDetail(
            id: id,
            title: title ?? "",
            overview: overview ?? "",
            posterURL: ImageURLBuilder.url(path: posterPath, size: .poster),
            backdropURL: ImageURLBuilder.url(path: backdropPath, size: .backdrop),
            releaseDate: releaseDate ?? "",
            rating: voteAverage ?? 0,
            runtime: runtime ?? 0,
            // `compactMap` transforma y descarta los `nil` en un solo paso.
            genres: (genres ?? []).compactMap { $0.name }.filter { !$0.isEmpty }
        )
    }
}

extension CastDTO {
    func toDomain() -> CastMember {
        CastMember(
            id: id,
            name: name ?? "",
            character: character ?? "",
            profileURL: ImageURLBuilder.url(path: profilePath, size: .profile)
        )
    }
}

extension CreditsResponseDTO {
    func toDomain() -> [CastMember] {
        (cast ?? []).map { $0.toDomain() }
    }
}

extension VideoDTO {
    func toDomain() -> MovieVideo {
        MovieVideo(
            id: id,
            key: key ?? "",
            name: name ?? "Tráiler",
            site: site ?? "",
            type: type ?? "",
            isOfficial: official ?? false
        )
    }
}

extension VideosResponseDTO {
    func toDomain() -> [MovieVideo] {
        (results ?? []).map { $0.toDomain() }
    }
}
