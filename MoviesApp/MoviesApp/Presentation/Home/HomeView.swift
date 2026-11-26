// HomeView.swift

import SwiftUI

/// Pantalla de inicio: banner destacado + carruseles por categoría.
struct HomeView: View {
    /// `@State` en una vista que POSEE su ViewModel: SwiftUI lo conserva mientras la
    /// vista exista, aunque el `body` se recalcule muchas veces.
    @State private var viewModel: HomeViewModel
    private let makeDetailViewModel: MovieDetailViewModelFactory

    /// Espacio de nombres para vincular tarjeta ↔ detalle en la animación de zoom.
    @Namespace private var namespace

    init(viewModel: HomeViewModel, makeDetailViewModel: @escaping MovieDetailViewModelFactory) {
        _viewModel = State(initialValue: viewModel)
        self.makeDetailViewModel = makeDetailViewModel
    }

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            switch viewModel.state {
            case .loading:
                HomeSkeletonView()
            case .error(let message):
                ErrorStateView(message: message) {
                    Task { await viewModel.load() }
                }
            case .success(let content):
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 28) {
                        if let featured = content.featuredMovie {
                            FeaturedMovieBanner(movie: featured, namespace: namespace)
                        }
                        MovieCarousel(title: "En Cines", movies: content.nowPlaying, section: "nowPlaying", namespace: namespace)
                        MovieCarousel(title: "Próximamente", movies: content.upcoming, section: "upcoming", namespace: namespace)
                        MovieCarousel(title: "Mejor Valoradas", movies: content.topRated, section: "topRated", namespace: namespace)
                        MovieCarousel(title: "Populares", movies: content.popular, section: "popular", namespace: namespace)
                    }
                    .padding(.bottom, 24)
                }
            }
        }
        // `.task` se ejecuta al aparecer la vista y se cancela solo al desaparecer.
        .task { await viewModel.loadIfNeeded() }
        .toolbar(.hidden, for: .navigationBar)
        .movieDetailDestination(namespace: namespace, makeViewModel: makeDetailViewModel)
    }
}

/// Carrusel horizontal de una categoría.
private struct MovieCarousel: View {
    let title: String
    let movies: [Movie]
    let section: String
    let namespace: Namespace.ID

    var body: some View {
        if !movies.isEmpty {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: title)
                    .padding(.horizontal, AppTheme.screenPadding)

                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 16) {
                        ForEach(movies) { movie in
                            MovieLink(movie: movie, section: section, namespace: namespace)
                                .frame(width: 190)
                        }
                    }
                    .padding(.horizontal, AppTheme.screenPadding)
                }
            }
        }
    }
}

/// Esqueleto de carga del inicio.
private struct HomeSkeletonView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                ShimmerBox(cornerRadius: 0)
                    .frame(height: 460)
                ShimmerBox(cornerRadius: 6)
                    .frame(width: 140, height: 24)
                    .padding(.horizontal, AppTheme.screenPadding)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(0..<3, id: \.self) { _ in
                            ShimmerBox()
                                .frame(width: 190, height: 285)
                        }
                    }
                    .padding(.horizontal, AppTheme.screenPadding)
                }
            }
        }
        .scrollDisabled(true)
    }
}
