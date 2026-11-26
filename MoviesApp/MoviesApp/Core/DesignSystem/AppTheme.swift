// AppTheme.swift
//
// SISTEMA DE DISEÑO: colores y medidas centralizados (equivalente a Color.kt/Theme.kt
// de Android). Si mañana quieres cambiar el dorado, lo cambias solo aquí.

import SwiftUI

enum AppTheme {
    /// Fondo base casi negro.
    static let background = Color(hex: 0x0A0A0A)
    /// Superficie de tarjetas y paneles.
    static let surface = Color(hex: 0x121212)
    /// Superficie un poco más clara (chips, placeholders).
    static let surfaceElevated = Color(hex: 0x1F1F1F)
    /// Dorado "cine" para calificaciones y acentos.
    static let gold = Color(hex: 0xF5C518)
    static let secondaryText = Color.white.opacity(0.6)

    static let cardCornerRadius: CGFloat = 16
    static let screenPadding: CGFloat = 20
}

extension Color {
    /// Crea un color desde un número hexadecimal: `Color(hex: 0xF5C518)`.
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}
