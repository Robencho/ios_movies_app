// APIClient.swift
//
// Cliente HTTP genérico basado en `URLSession` + `async/await`.
// Es el equivalente a Retrofit + OkHttp (con el interceptor de API key) en Android.
// No sabe nada de películas: solo sabe hacer GET y decodificar JSON.

import Foundation

struct APIClient: Sendable {
    private let session: URLSession
    private let baseURL: URL
    private let apiKey: String
    private let language: String

    /// Los valores por defecto permiten crear el cliente sin argumentos en producción
    /// y pasar uno distinto (ej: un `URLSession` falso) en pruebas.
    init(
        session: URLSession = .shared,
        baseURL: URL = AppConfiguration.apiBaseURL,
        apiKey: String = AppConfiguration.apiKey,
        language: String = AppConfiguration.language
    ) {
        self.session = session
        self.baseURL = baseURL
        self.apiKey = apiKey
        self.language = language
    }

    /// Hace un GET a `path` y decodifica la respuesta al tipo `Response`.
    ///
    /// - `<Response: Decodable>` es un *genérico*: la función sirve para cualquier tipo
    ///   que se pueda decodificar desde JSON; el compilador deduce cuál por el contexto.
    /// - `async throws`: es asíncrona (se llama con `await`) y puede lanzar errores
    ///   (se llama con `try`).
    /// - `language`: si es `nil`, usa el idioma por defecto del cliente (`es-ES`).
    ///   Permite sobrescribirlo puntualmente (ej: fallback a `en-US` en tráilers).
    func get<Response: Decodable>(
        _ path: String,
        queryItems: [URLQueryItem] = [],
        language: String? = nil
    ) async throws -> Response {
        // 1. Construir la URL con la api_key y el idioma en todas las peticiones.
        guard var components = URLComponents(
            url: baseURL.appending(path: path),
            resolvingAgainstBaseURL: false
        ) else {
            throw NetworkError.invalidURL
        }
        components.queryItems = [
            URLQueryItem(name: "api_key", value: apiKey),
            URLQueryItem(name: "language", value: language ?? self.language)
        ] + queryItems

        guard let url = components.url else { throw NetworkError.invalidURL }

        // 2. Ejecutar la petición.
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch let error as URLError {
            // Si la tarea se canceló a propósito (ej: el usuario siguió escribiendo en
            // el buscador) lo propagamos como cancelación, no como error de red.
            if error.code == .cancelled { throw CancellationError() }
            throw NetworkError.transport(error)
        }

        // 3. Validar el código HTTP (200...299 = éxito).
        guard let http = response as? HTTPURLResponse else { throw NetworkError.badStatus(-1) }
        guard (200..<300).contains(http.statusCode) else {
            throw NetworkError.badStatus(http.statusCode)
        }

        // 4. Decodificar el JSON. `convertFromSnakeCase` convierte `poster_path`
        //    en `posterPath` automáticamente.
        do {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw NetworkError.decoding(error)
        }
    }
}
