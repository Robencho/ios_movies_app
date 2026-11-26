// NetworkError.swift
//
// Errores propios de la capa de red. Al definir un `enum` que cumple `Error` y
// `LocalizedError`, podemos mostrar mensajes claros (en español) al usuario.

import Foundation

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case transport(URLError)
    case badStatus(Int)
    case decoding(Error)

    /// `errorDescription` es lo que devuelve `error.localizedDescription`.
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "La dirección de la petición no es válida."
        case .transport:
            return "No se pudo conectar. Revisa tu conexión a internet."
        case .badStatus(let code):
            return code == 401
                ? "La API key de TMDb no es válida."
                : "El servidor respondió con un error (\(code))."
        case .decoding:
            return "No se pudo interpretar la respuesta del servidor."
        }
    }
}
