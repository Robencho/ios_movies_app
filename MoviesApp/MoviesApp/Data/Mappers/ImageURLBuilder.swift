// ImageURLBuilder.swift

import Foundation

/// Arma URLs completas de imágenes de TMDb.
/// La API solo devuelve rutas parciales como "/abc123.jpg"; hay que anteponer
/// la URL base y un tamaño.
enum ImageURLBuilder {
    /// Tamaños disponibles en el CDN de TMDb (el número es el ancho en píxeles).
    enum Size: String {
        case profile = "w185"
        case poster = "w500"
        case backdrop = "w1280"
    }

    private static let baseURL = "https://image.tmdb.org/t/p/"

    /// Devuelve `nil` si la película no tiene imagen (ruta nula o vacía).
    static func url(path: String?, size: Size) -> URL? {
        guard let path, !path.isEmpty else { return nil }
        return URL(string: baseURL + size.rawValue + path)
    }
}
