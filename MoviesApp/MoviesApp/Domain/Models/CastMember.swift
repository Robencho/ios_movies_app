// CastMember.swift

import Foundation

/// Un actor del reparto de una película.
struct CastMember: Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
    /// Personaje que interpreta.
    let character: String
    let profileURL: URL?
}
