// MovieDetailView.swift

import SwiftUI

/// Pantalla de detalle "modo cine": backdrop, póster flotante, botón de tráiler,
/// géneros, sinopsis, tráilers y avances, reparto y películas similares.
struct MovieDetailView: View {
    @State private var viewModel: MovieDetailViewModel
    /// Video seleccionado para abrir en el modal reproductor (`nil` = modal cerrado).
    @State private var selectedVideo: MovieVideo?

    init(viewModel: MovieDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            switch viewModel.state {
            case .loading:
                MovieDetailSkeleton()
            case .error(let message):
                ErrorStateView(message: message) {
                    Task { await viewModel.load() }
                }
            case .success(let detail):
                MovieDetailContent(detail: detail) { video in
                    selectedVideo = video
                }
            }
        }
        .task { await viewModel.loadIfNeeded() }
        // `.sheet(item:)`: muestra el modal cuando `selectedVideo` no es `nil`, y lo
        // pone en `nil` automáticamente al cerrarlo (destruyendo el WKWebView).
        .sheet(item: $selectedVideo) { video in
            TrailerPlayerSheet(video: video)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationBackground(AppTheme.background)
        }
        // Barra de navegación transparente sobre el backdrop. Mantenemos el botón
        // "atrás" nativo para conservar el gesto de deslizar para volver.
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if case .success = viewModel.state {
                    favoriteButton
                }
            }
        }
    }

    private var favoriteButton: some View {
        Button {
            Task { await viewModel.toggleFavorite() }
        } label: {
            Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                .foregroundStyle(viewModel.isFavorite ? AppTheme.gold : .white)
                // Pequeña animación al cambiar de ícono.
                .contentTransition(.symbolEffect(.replace))
        }
        .accessibilityLabel(viewModel.isFavorite ? "Quitar de favoritos" : "Agregar a favoritos")
        // Vibración suave cada vez que cambia el valor.
        .sensoryFeedback(.success, trigger: viewModel.isFavorite)
    }
}

// MARK: - Contenido

private struct MovieDetailContent: View {
    let detail: MovieDetail
    /// Closure que avisa a `MovieDetailView` qué video reproducir en el modal.
    let onSelectVideo: (MovieVideo) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                backdrop
                titleRow
                    // Margen negativo: sube el bloque para que el póster se solape
                    // con el backdrop.
                    .padding(.top, -110)

                // Botón principal "Ver Tráiler" en la cabecera (solo si hay tráiler).
                if let trailer = detail.primaryTrailer {
                    Button {
                        onSelectVideo(trailer)
                    } label: {
                        Label("Ver Tráiler", systemImage: "play.fill")
                            .font(.headline)
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(AppTheme.gold, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, AppTheme.screenPadding)
                    .padding(.top, 20)
                }

                VStack(alignment: .leading, spacing: 28) {
                    infoCard
                    if !detail.videos.isEmpty { trailersSection }
                    if !detail.cast.isEmpty { castSection }
                    if !detail.similarMovies.isEmpty { similarSection }
                }
                .padding(.top, 24)
                .padding(.bottom, 32)
            }
        }
        .ignoresSafeArea(edges: .top)
    }

    private var backdrop: some View {
        Color.clear
            .frame(height: 360)
            .overlay { RemoteImage(url: detail.backdropURL ?? detail.posterURL) }
            .overlay {
                LinearGradient(
                    colors: [.black.opacity(0.35), .clear, AppTheme.background],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
    }

    private var titleRow: some View {
        HStack(alignment: .bottom, spacing: 16) {
            RemoteImage(url: detail.posterURL)
                .frame(width: 120, height: 180)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))

            VStack(alignment: .leading, spacing: 8) {
                Text(detail.title)
                    .font(.title.bold())
                    .foregroundStyle(.white)
                    .lineLimit(3)

                HStack(spacing: 12) {
                    RatingLabel(rating: detail.rating)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(AppTheme.gold.opacity(0.2), in: RoundedRectangle(cornerRadius: 8))
                    if let runtime = detail.runtimeText {
                        Text(runtime)
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                }

                if !detail.releaseDate.isEmpty {
                    Text("Estreno: \(detail.releaseDate)")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
        }
        .padding(.horizontal, AppTheme.screenPadding)
    }

    private var infoCard: some View {
        VStack(alignment: .leading, spacing: 24) {
            if !detail.genres.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Géneros")
                        .font(.headline)
                        .foregroundStyle(AppTheme.gold)
                    FlowLayout(spacing: 10) {
                        ForEach(detail.genres, id: \.self) { genre in
                            Text(genre)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(AppTheme.surfaceElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(.white.opacity(0.12))
                                )
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "Sinopsis", font: .title3)
                Text(detail.overview.isEmpty ? "Sin sinopsis disponible." : detail.overview)
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.75))
                    .lineSpacing(4)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .padding(.horizontal, 12)
    }

    private var trailersSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Tráilers y Avances", font: .title3)
                .padding(.horizontal, AppTheme.screenPadding)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: 16) {
                    ForEach(detail.videos) { video in
                        TrailerCardView(video: video) {
                            onSelectVideo(video)
                        }
                    }
                }
                .padding(.horizontal, AppTheme.screenPadding)
            }
        }
    }

    private var castSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Reparto Principal", font: .title3)
                .padding(.horizontal, AppTheme.screenPadding)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: 16) {
                    ForEach(detail.cast.prefix(20)) { member in
                        CastMemberView(member: member)
                    }
                }
                .padding(.horizontal, AppTheme.screenPadding)
            }
        }
    }

    private var similarSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Películas Similares", font: .title3)
                .padding(.horizontal, AppTheme.screenPadding)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 16) {
                    ForEach(detail.similarMovies) { movie in
                        // namespace nil: navegar a otra película sin animación de zoom.
                        MovieLink(movie: movie, section: "similar", namespace: nil)
                            .frame(width: 150)
                    }
                }
                .padding(.horizontal, AppTheme.screenPadding)
            }
        }
    }
}

/// Tarjeta 16:9 para un tráiler o avance: miniatura de YouTube, botón de Play translúcido y título.
private struct TrailerCardView: View {
    let video: MovieVideo
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                // Miniatura 16:9 con superposición oscura y botón Play translúcido.
                Color.clear
                    .aspectRatio(16.0 / 9.0, contentMode: .fit)
                    .overlay { RemoteImage(url: video.thumbnailURL, fallbackSystemImage: "play.tv") }
                    .overlay { Color.black.opacity(0.28) }
                    .overlay {
                        Image(systemName: "play.fill")
                            .font(.title3)
                            .foregroundStyle(.white)
                            .frame(width: 52, height: 52)
                            // `.ultraThinMaterial` crea el efecto vidrio translúcido nativo de iOS.
                            .background(.ultraThinMaterial, in: Circle())
                            .overlay(Circle().stroke(.white.opacity(0.35), lineWidth: 1))
                    }
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))

                Text(video.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .frame(width: 240)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Reproducir \(video.name)")
    }
}

private struct CastMemberView: View {
    let member: CastMember

    var body: some View {
        VStack(spacing: 6) {
            RemoteImage(url: member.profileURL, fallbackSystemImage: "person.fill")
                .frame(width: 84, height: 84)
                .clipShape(Circle())
            Text(member.name)
                .font(.footnote.bold())
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            Text(member.character)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(width: 96)
        .accessibilityElement(children: .combine)
    }
}

private struct MovieDetailSkeleton: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            ShimmerBox(cornerRadius: 0).frame(height: 360)
            HStack(spacing: 16) {
                ShimmerBox().frame(width: 120, height: 180)
                VStack(alignment: .leading, spacing: 12) {
                    ShimmerBox(cornerRadius: 6).frame(height: 28)
                    ShimmerBox(cornerRadius: 6).frame(width: 120, height: 20)
                }
            }
            .padding(.horizontal, AppTheme.screenPadding)
            .padding(.top, -110)
            ShimmerBox(cornerRadius: 28)
                .frame(height: 260)
                .padding(.horizontal, 12)
            Spacer()
        }
        .ignoresSafeArea(edges: .top)
    }
}

// MARK: - Formato

private extension MovieDetail {
    /// "2h 25m" (nil si no hay duración).
    var runtimeText: String? {
        guard runtime > 0 else { return nil }
        let hours = runtime / 60
        let minutes = runtime % 60
        return hours > 0 ? "\(hours)h \(minutes)m" : "\(minutes)m"
    }
}
