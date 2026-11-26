// FavoritesView.swift

import SwiftUI

struct FavoritesView: View {
    @State private var viewModel: FavoritesViewModel
    private let makeDetailViewModel: MovieDetailViewModelFactory
    @Namespace private var namespace

    init(viewModel: FavoritesViewModel, makeDetailViewModel: @escaping MovieDetailViewModelFactory) {
        _viewModel = State(initialValue: viewModel)
        self.makeDetailViewModel = makeDetailViewModel
    }

    var body: some View {
        VStack(spacing: 20) {
            SectionHeader(title: "Mis Favoritos", font: .largeTitle)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)

            content
        }
        .background(AppTheme.background.ignoresSafeArea())
        // `.task` corre cada vez que la vista aparece (al volver a la pestaña o desde
        // el detalle), así la lista siempre está al día.
        .task { await viewModel.refresh() }
        .toolbar(.hidden, for: .navigationBar)
        .movieDetailDestination(namespace: namespace, makeViewModel: makeDetailViewModel)
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            Spacer()
        case .empty:
            MessageStateView(
                systemImage: "heart",
                title: "No tienes películas favoritas aún",
                message: "Toca el corazón en el detalle de una película para guardarla aquí."
            )
        case .error(let message):
            ErrorStateView(message: message) {
                Task { await viewModel.refresh() }
            }
        case .success(let movies):
            ScrollView {
                MovieGridView(movies: movies, section: "favorites", namespace: namespace)
                    .padding(.bottom, 24)
            }
        }
    }
}
