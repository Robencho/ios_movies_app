// Movie.swift
//
// CAPA DOMAIN: modelos de negocio puros.
// Regla de Clean Architecture: esta capa NO conoce ni la red (JSON), ni la base de
// datos, ni SwiftUI. Solo describe "qué es una película" para nuestra app.

import Foundation

/// Resumen de una película (lo que se muestra en tarjetas y listas).
///
/// - `struct`: tipo por valor, inmutable (`let`) → seguro y predecible.
/// - `Identifiable`: permite usarla directo en `ForEach`/`List` (necesita `id`).
/// - `Hashable`: permite compararla y usarla en `Set`/navegación.
/// - `Sendable`: se puede pasar con seguridad entre hilos (concurrencia de Swift).
struct Movie: Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let overview: String
    let posterURL: URL?
    let backdropURL: URL?
    let releaseDate: String
    let rating: Double

    /// Año de estreno (los 4 primeros caracteres de "2026-07-29").
    var releaseYear: String { String(releaseDate.prefix(4)) }
}
