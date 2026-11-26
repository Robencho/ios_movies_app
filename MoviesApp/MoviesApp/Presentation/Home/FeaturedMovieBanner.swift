// FeaturedMovieBanner.swift

import SwiftUI

/// Banner grande de la película destacada ("DESTACADA HOY") con botón "Ver Detalle".
struct FeaturedMovieBanner: View {
    let movie: Movie
    let namespace: Namespace.ID

    var body: some View {
        Color.clear
            .frame(height: 500)
            .overlay { RemoteImage(url: movie.backdropURL ?? movie.posterURL) }
            .overlay {
                // Oscurece arriba (para la marca) y abajo (para el texto).
                LinearGradient(
                    stops: [
                        .init(color: .black.opacity(0.45), location: 0),
                        .init(color: .clear, location: 0.3),
                        .init(color: AppTheme.background.opacity(0.7), location: 0.7),
                        .init(color: AppTheme.background, location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .overlay(alignment: .topLeading) {
                SectionHeader(title: "MOVIES AI", font: .largeTitle)
                    .padding(AppTheme.screenPadding)
            }
            .overlay(alignment: .bottomLeading) {
                info
            }
    }

    private var info: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("DESTACADA HOY", systemImage: "circle.fill")
                .labelStyle(BadgeLabelStyle())

            Text(movie.title)
                .font(.system(size: 40, weight: .bold))
                .foregroundStyle(.white)
                .lineLimit(2)

            HStack(spacing: 12) {
                RatingLabel(rating: movie.rating, font: .title3)
                Text(movie.releaseYear)
                    .font(.title3)
                    .foregroundStyle(AppTheme.secondaryText)
            }

            Text(movie.overview)
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
                .lineLimit(2)

            // El botón es en realidad un NavigationLink: al tocarlo empuja el detalle.
            NavigationLink(
                value: MovieRoute(movieID: movie.id, transitionID: "featured-\(movie.id)")
            ) {
                Label("Ver Detalle", systemImage: "info.circle.fill")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 14)
                    .background(AppTheme.gold, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)
            .matchedTransitionSource(id: "featured-\(movie.id)", in: namespace)
            .padding(.top, 4)
        }
        .padding(AppTheme.screenPadding)
    }
}

/// Estilo de etiqueta tipo "pastilla" dorada.
private struct BadgeLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            configuration.icon.font(.system(size: 8))
            configuration.title.font(.subheadline.bold())
        }
        .foregroundStyle(AppTheme.gold)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(AppTheme.gold.opacity(0.2), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
