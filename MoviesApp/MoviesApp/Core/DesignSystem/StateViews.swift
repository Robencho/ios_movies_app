// StateViews.swift
//
// Vistas reutilizables para estados de pantalla: error y vacío.

import SwiftUI

/// Mensaje centrado con ícono. Base de los estados de error y vacío.
struct MessageStateView: View {
    let systemImage: String
    let title: String
    var message: String?
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: systemImage)
                .font(.system(size: 52))
                .foregroundStyle(AppTheme.gold)
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            if let message {
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                    .multilineTextAlignment(.center)
            }
            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.headline)
                        .foregroundStyle(.black)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 12)
                        .background(AppTheme.gold, in: Capsule())
                }
                .padding(.top, 8)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Estado de error con botón "Reintentar".
struct ErrorStateView: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        MessageStateView(
            systemImage: "wifi.exclamationmark",
            title: "Algo salió mal",
            message: message,
            actionTitle: "Reintentar",
            action: retry
        )
    }
}
