// MainView.swift

import SwiftUI

/// Contenedor principal con la barra de pestañas: Inicio · Buscar · Favoritos
/// (equivalente al `NavigationBar` de Material 3 en Android).
struct MainView: View {
    private let container: AppContainer

    // Los ViewModels de cada pestaña se crean una vez y viven mientras viva MainView,
    // así cada pestaña conserva su estado al cambiar entre ellas.
    @State private var homeViewModel: HomeViewModel
    @State private var searchViewModel: SearchViewModel
    @State private var favoritesViewModel: FavoritesViewModel

    init(container: AppContainer) {
        self.container = container
        _homeViewModel = State(initialValue: container.makeHomeViewModel())
        _searchViewModel = State(initialValue: container.makeSearchViewModel())
        _favoritesViewModel = State(initialValue: container.makeFavoritesViewModel())
    }

    var body: some View {
        // Cada pestaña tiene su propio NavigationStack (su propia pila de pantallas).
        TabView {
            Tab("Inicio", systemImage: "house.fill") {
                NavigationStack {
                    HomeView(viewModel: homeViewModel, makeDetailViewModel: makeDetailViewModel)
                }
            }
            Tab("Buscar", systemImage: "magnifyingglass") {
                NavigationStack {
                    SearchView(viewModel: searchViewModel, makeDetailViewModel: makeDetailViewModel)
                }
            }
            Tab("Favoritos", systemImage: "heart.fill") {
                NavigationStack {
                    FavoritesView(viewModel: favoritesViewModel, makeDetailViewModel: makeDetailViewModel)
                }
            }
        }
        // Color de acento: pestaña seleccionada y botón "atrás" en dorado.
        .tint(AppTheme.gold)
    }

    private func makeDetailViewModel(movieID: Int) -> MovieDetailViewModel {
        container.makeMovieDetailViewModel(movieID: movieID)
    }
}

#Preview {
    MainView(container: .preview)
        .preferredColorScheme(.dark)
}
