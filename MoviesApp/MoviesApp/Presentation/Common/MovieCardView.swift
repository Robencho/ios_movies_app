// MovieCardView.swift

import SwiftUI

/// Tarjeta de película: póster con degradado inferior, título, calificación y año.
/// Es una vista "tonta" (stateless): solo dibuja lo que recibe. No navega ni pide datos.
struct MovieCardView: View {
    let movie: Movie

    var body: some View {
        // Proporción 2:3 típica de un póster. `Color.clear` fija el tamaño y la
        // imagen/overlays se dibujan encima.
        Color.clear
            .aspectRatio(2.0 / 3.0, contentMode: .fit)
            .overlay { RemoteImage(url: movie.posterURL) }
            .overlay {
                // Degradado para que el texto blanco se lea sobre cualquier póster.
                LinearGradient(
                    colors: [.clear, .black.opacity(0.85)],
                    startPoint: .center,
                    endPoint: .bottom
                )
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(movie.title)
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .lineLimit(2)
                    HStack {
                        RatingLabel(rating: movie.rating, font: .footnote)
                        Spacer()
                        Text(movie.releaseYear)
                            .font(.footnote)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }
                .padding(12)
            }
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
            .accessibilityElement(children: .combine)
    }
}

/// Tarjeta tocable que navega al detalle y es el origen de la animación de zoom.
struct MovieLink: View {
    let movie: Movie
    /// Sección donde aparece ("nowPlaying", "favorites"...). Se combina con el id para
    /// que la misma película en dos carruseles tenga identificadores distintos.
    let section: String
    let namespace: Namespace.ID?

    var body: some View {
        let transitionID = "\(section)-\(movie.id)"
        NavigationLink(value: MovieRoute(movieID: movie.id, transitionID: namespace == nil ? nil : transitionID)) {
            MovieCardView(movie: movie)
        }
        .buttonStyle(.plain)
        .modifier(MatchedSourceModifier(transitionID: transitionID, namespace: namespace))
    }
}

private struct MatchedSourceModifier: ViewModifier {
    let transitionID: String
    let namespace: Namespace.ID?

    @ViewBuilder
    func body(content: Content) -> some View {
        if let namespace {
            content.matchedTransitionSource(id: transitionID, in: namespace)
        } else {
            content
        }
    }
}

/// Cuadrícula de 2 columnas (Buscar y Favoritos).
struct MovieGridView: View {
    let movies: [Movie]
    let section: String
    let namespace: Namespace.ID

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        // LazyVGrid solo crea las celdas visibles (eficiente con listas largas).
        LazyVGrid(columns: columns, spacing: 16) {
            ForEach(movies) { movie in
                MovieLink(movie: movie, section: section, namespace: namespace)
            }
        }
        .padding(.horizontal, AppTheme.screenPadding)
    }
}
