// Shimmer.swift
//
// Efecto de carga "esqueleto" (skeleton) con un brillo que recorre la forma.

import SwiftUI

/// Un `ViewModifier` encapsula un efecto reutilizable que se aplica con `.shimmer()`.
private struct ShimmerModifier: ViewModifier {
    /// Posición del brillo, de -0.6 (fuera, a la izquierda) a 1 (fuera, a la derecha).
    @State private var phase: CGFloat = -0.6

    func body(content: Content) -> some View {
        content
            .overlay {
                // GeometryReader entrega el tamaño disponible de la vista.
                GeometryReader { proxy in
                    LinearGradient(
                        colors: [.clear, .white.opacity(0.12), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: proxy.size.width * 0.6)
                    .offset(x: phase * proxy.size.width)
                }
            }
            .clipped()
            .onAppear {
                // Animación infinita y lineal.
                withAnimation(.linear(duration: 1.3).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }
}

extension View {
    /// Aplica el efecto shimmer a cualquier vista: `Rectangle().shimmer()`.
    func shimmer() -> some View {
        modifier(ShimmerModifier())
    }
}

/// Caja gris con shimmer: la pieza básica para construir los esqueletos de carga.
struct ShimmerBox: View {
    var cornerRadius: CGFloat = AppTheme.cardCornerRadius

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(AppTheme.surfaceElevated)
            .shimmer()
    }
}
