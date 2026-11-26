// HomeViewModel.swift
//
// VIEWMODEL (MVVM): mantiene el ESTADO de la pantalla y reacciona a eventos.
// No conoce SwiftUI (no importa vistas): solo expone datos observables.

import Foundation
import Observation

/// Estados posibles de la pantalla de inicio. Un `enum` con valores asociados hace
/// IMPOSIBLE tener estados contradictorios (ej: "cargando" y "error" a la vez).
/// Equivale al `sealed interface HomeUiState` de Kotlin.
enum HomeUiState: Equatable {
    case loading
    case success(HomeContent)
    case error(String)
}

/// `@MainActor`: todo el ViewModel corre en el hilo principal (la UI solo debe
///   tocarse desde ahí).
/// `@Observable`: SwiftUI redibuja automáticamente las vistas que lean sus propiedades
///   cuando cambien (reemplaza a `StateFlow` + `collectAsState`).
@MainActor
@Observable
final class HomeViewModel {
    /// `private(set)`: la vista puede leer el estado, pero solo el ViewModel lo cambia
    /// (flujo de datos unidireccional).
    private(set) var state: HomeUiState = .loading

    private let getHomeContent: GetHomeContentUseCase

    init(getHomeContent: GetHomeContentUseCase) {
        self.getHomeContent = getHomeContent
    }

    /// Carga solo si aún no hay datos (evita recargar al volver a la pestaña).
    func loadIfNeeded() async {
        if case .success = state { return }
        await load()
    }

    func load() async {
        state = .loading
        do {
            state = .success(try await getHomeContent())
        } catch is CancellationError {
            // La vista desapareció mientras cargaba: no es un error real.
        } catch {
            state = .error(error.localizedDescription)
        }
    }
}
