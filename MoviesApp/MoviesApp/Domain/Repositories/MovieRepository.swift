// MovieRepository.swift
//
// Un *protocolo* (equivalente a una interface de Kotlin) define QUÉ se puede hacer
// sin decir CÓMO. El dominio depende de este contrato; la capa Data lo implementa.
// Esto es la "Inversión de Dependencias" de Clean Architecture: el dominio no depende
// de la red, es la red la que se adapta al dominio. Además permite usar repositorios
// falsos (mocks) en pruebas y previews.

import Foundation

/// Contrato para obtener datos de películas desde la API.
///
/// `async throws` reemplaza al `Result<T>` de Kotlin: la función devuelve el valor
/// o lanza un error que el llamador atrapa con `do/catch`.
protocol MovieRepository: Sendable {
    func nowPlayingMovies() async throws -> [Movie]
    func upcomingMovies() async throws -> [Movie]
    func topRatedMovies() async throws -> [Movie]
    func popularMovies() async throws -> [Movie]
    func searchMovies(query: String) async throws -> [Movie]

    func movieDetail(id: Int) async throws -> MovieDetail
    func cast(movieID: Int) async throws -> [CastMember]
    func similarMovies(movieID: Int) async throws -> [Movie]
    func videos(movieID: Int) async throws -> [MovieVideo]
}
