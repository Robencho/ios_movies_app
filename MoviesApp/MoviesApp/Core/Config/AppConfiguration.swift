// AppConfiguration.swift
//
// Valores de configuración globales de la app. Centralizarlos en un solo lugar evita
// "strings mágicos" repartidos por el código.

import Foundation

enum AppConfiguration {
    /// URL base de la API de TMDb (v3).
    /// `URL(string:)` devuelve un opcional; usamos `!` solo porque es una constante
    /// que sabemos válida (si estuviera mal escrita, queremos enterarnos al instante).
    static let apiBaseURL = URL(string: "https://api.themoviedb.org/3")!

    /// Idioma de las respuestas (títulos y sinopsis en español).
    static let language = "es-ES"

    /// API key leída desde `Secrets.swift` (archivo local fuera de git).
    static let apiKey = Secrets.tmdbAPIKey
}
