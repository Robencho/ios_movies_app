// SearchView.swift

import SwiftUI

struct SearchView: View {
    @State private var viewModel: SearchViewModel
    private let makeDetailViewModel: MovieDetailViewModelFactory
    @Namespace private var namespace

    init(viewModel: SearchViewModel, makeDetailViewModel: @escaping MovieDetailViewModelFactory) {
        _viewModel = State(initialValue: viewModel)
        self.makeDetailViewModel = makeDetailViewModel
    }

    var body: some View {
        // `@Bindable` permite crear bindings (`$vm.query`) a un objeto @Observable.
        @Bindable var vm = viewModel

        VStack(spacing: 20) {
            searchField(text: $vm.query)
                .padding(.horizontal, AppTheme.screenPadding)
                .padding(.top, 8)

            content
        }
        .background(AppTheme.background.ignoresSafeArea())
        // Reacciona cuando cambia el texto escrito.
        .onChange(of: viewModel.query) { viewModel.queryDidChange() }
        .toolbar(.hidden, for: .navigationBar)
        .movieDetailDestination(namespace: namespace, makeViewModel: makeDetailViewModel)
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            MessageStateView(
                systemImage: "magnifyingglass",
                title: "Busca tu película",
                message: "Escribe el título de una película para empezar."
            )
        case .loading:
            ScrollView { SearchSkeleton() }
        case .empty:
            MessageStateView(
                systemImage: "film.stack",
                title: "Sin resultados",
                message: "No encontramos películas para tu búsqueda."
            )
        case .error(let message):
            ErrorStateView(message: message) { viewModel.retry() }
        case .success(let movies):
            ScrollView {
                MovieGridView(movies: movies, section: "search", namespace: namespace)
                    .padding(.bottom, 24)
            }
            // Cierra el teclado al hacer scroll.
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private func searchField(text: Binding<String>) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppTheme.gold)
            TextField(
                "Buscar películas",
                text: text,
                prompt: Text("Buscar películas").foregroundStyle(AppTheme.secondaryText)
            )
            .foregroundStyle(.white)
            .submitLabel(.search)
            .autocorrectionDisabled()

            if !text.wrappedValue.isEmpty {
                Button {
                    text.wrappedValue = ""
                } label: {
                    Image(systemName: "xmark")
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .accessibilityLabel("Borrar búsqueda")
            }
        }
        .padding(16)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.white.opacity(0.15))
        )
    }
}

private struct SearchSkeleton: View {
    private let columns = [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 16) {
            ForEach(0..<6, id: \.self) { _ in
                ShimmerBox()
                    .aspectRatio(2.0 / 3.0, contentMode: .fit)
            }
        }
        .padding(.horizontal, AppTheme.screenPadding)
    }
}
