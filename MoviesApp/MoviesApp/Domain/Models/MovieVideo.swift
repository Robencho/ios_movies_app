// MovieVideo.swift
//
// CAPA DOMAIN: modelo de negocio para un tráiler o avance de película.

import Foundation

/// Video asociado a una película (tráiler, teaser, clip...).
struct MovieVideo: Identifiable, Hashable, Sendable {
    let id: String
    /// Identificador del video en YouTube (ej: `"SUXWAEX2jlg"`).
    let key: String
    let name: String
    /// Plataforma donde está alojado (ej: `"YouTube"`).
    let site: String
    /// Tipo de video devuelto por TMDb (ej: `"Trailer"`, `"Teaser"`).
    let type: String
    let isOfficial: Bool

    /// `true` si el video está en YouTube y tiene clave válida.
    var isYouTube: Bool {
        site.caseInsensitiveCompare("YouTube") == .orderedSame && !key.isEmpty
    }

    /// Miniatura en alta calidad (16:9) generada por el CDN de YouTube.
    var thumbnailURL: URL? {
        URL(string: "https://img.youtube.com/vi/\(key)/hqdefault.jpg")
    }

    /// URL directa para abrir el video en la app de YouTube o en Safari.
    var youtubeURL: URL? {
        URL(string: "https://www.youtube.com/watch?v=\(key)")
    }

    /// Prioridad para ordenar los videos: primero tráilers oficiales, luego tráilers,
    /// luego teasers oficiales, luego teasers, y al final el resto.
    /// Un número menor significa mayor prioridad.
    var priorityRank: Int {
        let isTrailer = type.caseInsensitiveCompare("Trailer") == .orderedSame
        let isTeaser = type.caseInsensitiveCompare("Teaser") == .orderedSame

        switch (isTrailer, isTeaser, isOfficial) {
        case (true, _, true): return 0
        case (true, _, false): return 1
        case (_, true, true): return 2
        case (_, true, false): return 3
        case (_, _, true): return 4
        default: return 5
        }
    }
}
