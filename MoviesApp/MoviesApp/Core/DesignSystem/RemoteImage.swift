// RemoteImage.swift

import SwiftUI

/// Imagen descargada de internet (equivalente a `AsyncImage` de Coil en Android).
///
/// Se adapta al espacio que le des (`.frame`, `.aspectRatio`...), lo llena recortando
/// el sobrante, y muestra shimmer mientras carga o un ícono si falla / no hay URL.
struct RemoteImage: View {
    let url: URL?
    var fallbackSystemImage: String = "film"

    var body: some View {
        // `Color.clear` ocupa todo el espacio ofrecido; la imagen se dibuja encima
        // y `.clipped()` recorta lo que se salga. Es el truco estándar para que una
        // imagen con `scaledToFill` no desborde su contenedor.
        Color.clear
            .overlay {
                if url == nil {
                    placeholder
                } else {
                    // AsyncImage descarga y cachea (usa URLCache del sistema).
                    // `phase` indica el estado: vacío/cargando, éxito o fallo.
                    AsyncImage(url: url, transaction: Transaction(animation: .easeIn(duration: 0.25))) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        case .failure:
                            placeholder
                        default:
                            ShimmerBox(cornerRadius: 0)
                        }
                    }
                }
            }
            .clipped()
    }

    private var placeholder: some View {
        ZStack {
            AppTheme.surfaceElevated
            Image(systemName: fallbackSystemImage)
                .font(.title)
                .foregroundStyle(AppTheme.secondaryText)
        }
    }
}
