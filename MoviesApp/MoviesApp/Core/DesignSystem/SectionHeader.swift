// SectionHeader.swift

import SwiftUI

/// Título de sección con la barrita dorada vertical (ej: "En Cines", "Sinopsis").
struct SectionHeader: View {
    let title: String
    var font: Font = .title2

    var body: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 2)
                .fill(AppTheme.gold)
                .frame(width: 4, height: 24)
            Text(title)
                .font(font.bold())
                .foregroundStyle(.white)
        }
        // Accesibilidad: VoiceOver lo anuncia como encabezado.
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Calificación con estrella dorada y 1 decimal (ej: ★ 7.8).
struct RatingLabel: View {
    let rating: Double
    var font: Font = .subheadline

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .foregroundStyle(AppTheme.gold)
            Text(rating.formattedRating)
                .foregroundStyle(.white)
        }
        .font(font.bold())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Calificación \(rating.formattedRating)")
    }
}

extension Double {
    /// "7.8" siempre con un decimal y punto (independiente del idioma del teléfono).
    var formattedRating: String {
        let rounded = (self * 10).rounded() / 10
        return String(rounded)
            .split(separator: ".")
            .enumerated()
            .map { $0.offset == 0 ? String($0.element) : String($0.element.prefix(1)) }
            .joined(separator: ".")
    }
}
