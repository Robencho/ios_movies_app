// SearchViewModel.swift

import Foundation
import Observation

enum SearchUiState: Equatable {
    /// Aún no se ha escrito nada.
    case idle
    case loading
    case success([Movie])
    case empty
    case error(String)
}

@MainActor
@Observable
final class SearchViewModel {
    /// Texto del buscador. La vista lo enlaza con `TextField` mediante `$viewModel.query`.
    var query = ""
    private(set) var state: SearchUiState = .idle

    private let searchMovies: SearchMoviesUseCase
    /// Tarea de búsqueda en curso; se cancela si el usuario sigue escribiendo.
    private var searchTask: Task<Void, Never>?

    /// Espera antes de buscar (debounce) para no llamar a la API en cada tecla.
    private let debounce: Duration = .milliseconds(400)

    init(searchMovies: SearchMoviesUseCase) {
        self.searchMovies = searchMovies
    }

    /// La vista lo llama cada vez que cambia `query`.
    func queryDidChange() {
        // 1. Cancelar la búsqueda anterior (si aún no terminaba).
        searchTask?.cancel()

        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            state = .idle
            return
        }

        // 2. Programar una nueva búsqueda tras el debounce.
        //    `[weak self]` evita que la tarea mantenga vivo al ViewModel.
        searchTask = Task { [weak self] in
            do {
                try await Task.sleep(for: self?.debounce ?? .milliseconds(400))
                await self?.performSearch(trimmed)
            } catch {
                // Task.sleep lanza CancellationError si cancelaron: simplemente salimos.
            }
        }
    }

    private func performSearch(_ text: String) async {
        state = .loading
        do {
            let movies = try await searchMovies(query: text)
            // Si mientras esperábamos el usuario escribió otra cosa, descartamos.
            guard !Task.isCancelled else { return }
            state = movies.isEmpty ? .empty : .success(movies)
        } catch is CancellationError {
            // Reemplazada por una búsqueda más reciente.
        } catch {
            guard !Task.isCancelled else { return }
            state = .error(error.localizedDescription)
        }
    }

    func retry() {
        queryDidChange()
    }
}
