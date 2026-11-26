// TrailerPlayerSheet.swift
//
// Diálogo modal oscuro para reproducir un tráiler de YouTube embebido usando `WKWebView`.
// También enseña cómo integrar un componente de UIKit/WebKit (`WKWebView`) dentro de
// SwiftUI mediante `UIViewRepresentable` y cómo destruirlo de forma segura al cerrar.

import SwiftUI
import WebKit
#if canImport(UIKit)
import UIKit
#endif

/// Modal oscuro que reproduce un `MovieVideo` embebido y ofrece abrirlo en YouTube.
struct TrailerPlayerSheet: View {
    let video: MovieVideo

    /// `@Environment(\.dismiss)` permite cerrar el modal desde dentro.
    @Environment(\.dismiss) private var dismiss
    /// `@Environment(\.openURL)` abre enlaces externos (la app de YouTube si está
    /// instalada, o Safari si no lo está).
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 20) {
            header

            // Reproductor 16:9 con bordes redondeados.
            YouTubePlayerView(videoKey: video.key)
                .aspectRatio(16.0 / 9.0, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                        .stroke(.white.opacity(0.12))
                )

            if let youtubeURL = video.youtubeURL {
                Button {
                    openURL(youtubeURL)
                } label: {
                    Label("Abrir en YouTube", systemImage: "play.rectangle.fill")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(AppTheme.surfaceElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(.white.opacity(0.15))
                        )
                }
                .buttonStyle(.plain)
            }

            Spacer(minLength: 0)
        }
        .padding(AppTheme.screenPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(AppTheme.background.ignoresSafeArea())
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                if !video.type.isEmpty {
                    Text(video.isOfficial ? "\(video.type) · Oficial" : video.type)
                        .font(.caption.bold())
                        .foregroundStyle(AppTheme.gold)
                }
                Text(video.name)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .lineLimit(2)
            }

            Spacer()

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(AppTheme.surfaceElevated, in: Circle())
            }
            .accessibilityLabel("Cerrar reproductor")
        }
    }
}

// MARK: - Puente SwiftUI ↔ WKWebView

/// `UIViewRepresentable` es el protocolo que permite usar cualquier vista de UIKit
/// (como `WKWebView`) dentro de SwiftUI.
/// Su ciclo de vida tiene 3 pasos clave:
/// 1. `makeUIView`: crea la vista una sola vez.
/// 2. `updateUIView`: la actualiza si cambian los datos de SwiftUI.
/// 3. `dismantleUIView`: limpia y detiene recursos cuando la vista desaparece.
#if canImport(UIKit)
private struct YouTubePlayerView: UIViewRepresentable {
    let videoKey: String

    /// El `Coordinator` actúa como delegado de UIKit/WebKit (`WKNavigationDelegate`)
    /// porque SwiftUI usa `struct` y los delegados de UIKit requieren una `class`.
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        // Permite reproducir el video dentro del recuadro 16:9 sin forzar pantalla completa.
        config.allowsInlineMediaPlayback = true
        // Permite reproducción automática al abrir el modal.
        config.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.backgroundColor = .black
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        // Evita recargar el video si SwiftUI redibuja la vista con el mismo `videoKey`.
        guard context.coordinator.loadedVideoKey != videoKey else { return }
        context.coordinator.loadedVideoKey = videoKey

        // Validación de seguridad: las claves de YouTube solo tienen letras, números, '-' y '_'.
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_"))
        guard !videoKey.isEmpty,
              videoKey.unicodeScalars.allSatisfy({ allowed.contains($0) }),
              let url = URL(string: "https://www.youtube-nocookie.com/embed/\(videoKey)?playsinline=1&rel=0&autoplay=1")
        else { return }

        var request = URLRequest(url: url)
        // Cabecera `Referer`: evita el error 153 de YouTube en `WKWebView` de iOS.
        request.setValue("https://www.youtube-nocookie.com", forHTTPHeaderField: "Referer")
        webView.load(request)
    }

    /// Se ejecuta automáticamente al cerrar el modal: detiene la carga y vacía el contenido
    /// para garantizar que el audio/video no siga reproduciéndose en segundo plano.
    static func dismantleUIView(_ webView: WKWebView, coordinator: Coordinator) {
        webView.stopLoading()
        webView.navigationDelegate = nil
        webView.loadHTMLString("", baseURL: nil)
    }

    /// Delegado de seguridad: restringe qué URLs puede navegar el `WKWebView`.
    final class Coordinator: NSObject, WKNavigationDelegate {
        var loadedVideoKey: String?

        private let allowedHosts: Set<String> = [
            "www.youtube-nocookie.com",
            "www.youtube.com",
            "youtube.com",
            "m.youtube.com",
            "consent.youtube.com",
            "accounts.google.com"
        ]

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.cancel)
                return
            }

            // Permitimos `about:blank` (usado al limpiar el WebView al cerrar).
            if url.absoluteString == "about:blank" {
                decisionHandler(.allow)
                return
            }

            // Solo permitimos HTTPS hacia dominios oficiales de YouTube.
            let isHTTPS = url.scheme?.lowercased() == "https"
            let host = url.host?.lowercased() ?? ""
            decisionHandler(isHTTPS && allowedHosts.contains(host) ? .allow : .cancel)
        }
    }
}
#else
/// Respaldo para macOS (solo necesario si se compila el target en macOS).
private struct YouTubePlayerView: View {
    let videoKey: String
    var body: some View {
        Color.black
    }
}
#endif
