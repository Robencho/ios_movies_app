// MovieRoute.swift
//
// Navegación tipada. `NavigationStack` guarda una "ruta" (los valores que empujaste);
// cada tipo de valor se asocia a una pantalla con `.navigationDestination(for:)`.

import SwiftUI

/// Destino "detalle de película".
struct MovieRoute: Hashable {
    let movieID: Int
    /// Identificador de la tarjeta que se tocó, para la animación de zoom.
    /// `nil` = sin animación compartida (ej: al navegar desde una película similar).
    let transitionID: String?
}

/// Tipo de función que crea el ViewModel de detalle (la inyecta `AppContainer`).
typealias MovieDetailViewModelFactory = @MainActor (Int) -> MovieDetailViewModel

private struct ZoomTransitionModifier: ViewModifier {
    let transitionID: String?
    let namespace: Namespace.ID

    @ViewBuilder
    func body(content: Content) -> some View {
        if let transitionID {
            content.navigationTransition(.zoom(sourceID: transitionID, in: namespace))
        } else {
            content
        }
    }
}

extension View {
    /// Registra la pantalla de detalle como destino de `MovieRoute` y la anima con un
    /// zoom desde la tarjeta tocada (equivalente a Shared Element Transitions de Compose).
    func movieDetailDestination(
        namespace: Namespace.ID,
        makeViewModel: @escaping MovieDetailViewModelFactory
    ) -> some View {
        navigationDestination(for: MovieRoute.self) { route in
            MovieDetailView(viewModel: makeViewModel(route.movieID))
                .modifier(ZoomTransitionModifier(transitionID: route.transitionID, namespace: namespace))
        }
    }
}
