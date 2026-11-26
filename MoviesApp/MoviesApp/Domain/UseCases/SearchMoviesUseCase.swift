// SearchMoviesUseCase.swift

import Foundation

struct SearchMoviesUseCase: Sendable {
    let repository: any MovieRepository

    func callAsFunction(query: String) async throws -> [Movie] {
        try await repository.searchMovies(query: query)
    }
}
