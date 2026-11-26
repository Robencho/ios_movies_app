// HomeContent.swift

import Foundation

/// Todo el contenido de la pantalla de inicio: las cuatro categorías.
struct HomeContent: Equatable, Sendable {
    let nowPlaying: [Movie]
    let upcoming: [Movie]
    let topRated: [Movie]
    let popular: [Movie]

    /// Película destacada del banner: la primera disponible en este orden de prioridad.
    var featuredMovie: Movie? {
        nowPlaying.first ?? popular.first ?? topRated.first ?? upcoming.first
    }

    var isEmpty: Bool {
        nowPlaying.isEmpty && upcoming.isEmpty && topRated.isEmpty && popular.isEmpty
    }
}
