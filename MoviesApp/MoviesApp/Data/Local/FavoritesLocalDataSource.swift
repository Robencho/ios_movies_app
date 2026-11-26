// FavoritesLocalDataSource.swift
//
// Acceso directo a la base de datos (equivalente al DAO de Room).
// Solo sabe de SwiftData; no conoce nada de la UI.

import Foundation
import SwiftData

@MainActor
final class FavoritesLocalDataSource {
    /// Mantenemos una referencia fuerte al `ModelContainer` para que ARC (el gestor
    /// automático de memoria de Swift) NO lo destruya en memoria.
    /// `ModelContext` no retiene a su contenedor: si nadie guarda `modelContainer`,
    /// se libera al terminar `init` y cualquier consulta posterior provoca un crash.
    private let modelContainer: ModelContainer

    /// `ModelContext` es el "cuaderno de trabajo" de SwiftData: aquí se consultan,
    /// insertan y borran objetos, y `save()` confirma los cambios en disco.
    private var context: ModelContext { modelContainer.mainContext }

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }

    func allFavorites() throws -> [FavoriteMovieEntity] {
        // FetchDescriptor = la consulta (SELECT ... ORDER BY addedAt DESC).
        let descriptor = FetchDescriptor<FavoriteMovieEntity>(
            sortBy: [SortDescriptor(\.addedAt, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    func entity(id: Int) throws -> FavoriteMovieEntity? {
        // Como la lista de favoritos es pequeña, traemos los registros y buscamos en
        // memoria con `first(where:)`. Además evitamos conflictos de `#Predicate` con
        // la propiedad `id` interna de SwiftData (`PersistentIdentifier`).
        try context.fetch(FetchDescriptor<FavoriteMovieEntity>()).first { $0.id == id }
    }

    func insert(_ entity: FavoriteMovieEntity) throws {
        context.insert(entity)
        try context.save()
    }

    func delete(_ entity: FavoriteMovieEntity) throws {
        context.delete(entity)
        try context.save()
    }
}
