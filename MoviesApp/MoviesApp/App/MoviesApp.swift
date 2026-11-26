// MoviesApp.swift

import SwiftUI
import SwiftData

/// Punto de entrada de la app (`@main`). Crea la base de datos y el contenedor de
/// dependencias una sola vez, y muestra la pantalla principal.
@main
struct MoviesApp: App {
    private let container: AppContainer

    init() {
        do {
            // ModelContainer = la base de datos SwiftData (archivo SQLite en disco).
            let modelContainer = try ModelContainer(for: FavoriteMovieEntity.self)
            container = AppContainer.live(modelContainer: modelContainer)
        } catch {
            // Sin base de datos la app no puede funcionar correctamente.
            fatalError("No se pudo crear la base de datos: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            MainView(container: container)
                // La app es oscura por diseño (igual que la versión Android).
                .preferredColorScheme(.dark)
        }
    }
}
