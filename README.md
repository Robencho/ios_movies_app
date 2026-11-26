# 🎬 MoviesApp — iOS Nativo (TMDb)

Aplicación móvil nativa para iOS desarrollada 100% con tecnologías de Apple (**Swift**, **SwiftUI**, **SwiftData**, **Observation**, **URLSession** y **WebKit**) bajo **Clean Architecture + MVVM**, consumiendo la API oficial v3 de **The Movie Database (TMDb)**.

Construida siguiendo la metodología **SDD (Specification-Driven Development)** con reglas, skills y especificaciones versionadas en el repositorio, y con documentación educativa en español orientada al aprendizaje de desarrollo iOS nativo.

---

## 📸 Capturas de Pantalla

<p align="center">
  <img src="screenshots/movies_home.png" width="18%" alt="Home Screen" />
  &nbsp;
  <img src="screenshots/movies_detail.png" width="18%" alt="Movie Detail Screen" />
  &nbsp;
  <img src="screenshots/movies_triller.png" width="18%" alt="Trailer Player Modal" />
  &nbsp;
  <img src="screenshots/movies_search.png" width="18%" alt="Search Screen" />
  &nbsp;
  <img src="screenshots/movies_favorites.png" width="18%" alt="Favorites Screen" />
</p>

---

## 🚀 Características Principales

- **🧭 Inicio Multi-Categoría:** Banner de película destacada (*"DESTACADA HOY"*) y carruseles horizontales (*En Cines*, *Próximamente*, *Mejor Valoradas* y *Populares*) cargados en paralelo con `async let` y tolerancia a fallos parciales.
- **📱 Detalle Inmersivo ("Modo Cine"):** Cabecera con backdrop y degradado, póster flotante, calificación, duración, chips de géneros (`FlowLayout`), sinopsis, **reparto principal** y **películas similares** navegables.
- **▶️ Tráilers y Avances:** Integración con `GET /movie/{id}/videos` con fallback automático `es-ES` → `en-US`, filtrado de YouTube priorizando tráilers oficiales, carrusel `16:9` y **reproductor modal oscuro con `WKWebView` seguro** + opción para abrir en la app de YouTube.
- **🔍 Búsqueda en Tiempo Real:** Búsqueda contra TMDb con *debounce* cancelable de `400 ms` usando Swift Concurrency (`Task.sleep`).
- **❤️ Favoritos Offline con SwiftData:** Guarda y consulta tus películas favoritas sin conexión desde la pestaña dedicada, con feedback háptico (`sensoryFeedback`).
- **✨ Transiciones y UX Nativa:** Modo oscuro forzado (`#0A0A0A` / `#121212` / dorado `#F5C518`), esqueletos animados (`ShimmerBox`), accesibilidad y transiciones nativas de zoom (`.navigationTransition(.zoom)`).

---

## 🏛️ Arquitectura (Clean Architecture + MVVM)

El proyecto aplica **Clean Architecture** estricta (`Presentation → Domain ← Data`) sin librerías externas:

```text
movies_app/
├── AGENTS.md                   # Regla principal universal para agentes de IA
├── .agents/
│   ├── rules/                  # Reglas de arquitectura, UI, testing y flujo SDD
│   └── skills/                 # Runbooks paso a paso (SDD, testing, SwiftUI)
├── specs/                      # Especificaciones técnicas de cada módulo
├── screenshots/                # Capturas de pantalla de la app
├── Secrets.swift.example       # Plantilla para la API key de TMDb
└── MoviesApp/MoviesApp/
    ├── App/                    # @main (MoviesApp), Composition Root (AppContainer), MainView
    ├── Core/                   # Config, Networking (APIClient), DesignSystem (AppTheme, Shimmer...)
    ├── Domain/                 # Modelos puros, protocolos de repositorio y UseCases
    ├── Data/                   # DTOs, TMDBService, Mappers, SwiftData y Repositorios
    ├── Presentation/           # Pantallas SwiftUI + ViewModels (@MainActor @Observable)
    └── Preview/                # Datos y repositorios mock para #Preview sin internet
```

---

## 🛠️ Stack Tecnológico (100% Nativo)

- **Lenguaje:** Swift 5 (concurrencia moderna `async/await`, `async let`, `Sendable`, `@MainActor`)
- **UI:** SwiftUI + `NavigationStack` + transiciones `.zoom` + `Layout` personalizado
- **Estado:** Observation (`@Observable`, `@State`, `@Bindable`) + Flujo de Datos Unidireccional (UDF)
- **Red:** `URLSession` + `JSONDecoder` (`.convertFromSnakeCase`)
- **Persistencia Local:** SwiftData (`@Model`, `ModelContainer`)
- **Video Embebido:** WebKit (`WKWebView` vía `UIViewRepresentable` con `WKNavigationDelegate` restringido)
- **Inyección de Dependencias:** Manual por constructor desde `AppContainer`

---

## ⚙️ Configuración y Ejecución

1. Clona el repositorio:
   ```bash
   git clone https://github.com/Robencho/ios_movies_app.git
   cd ios_movies_app
   ```
2. Crea tu archivo local de secretos copiando la plantilla:
   ```bash
   cp Secrets.swift.example MoviesApp/MoviesApp/Core/Config/Secrets.swift
   ```
3. Edita `MoviesApp/MoviesApp/Core/Config/Secrets.swift` y coloca tu API key v3 de [TMDb](https://www.themoviedb.org/settings/api):
   ```swift
   enum Secrets {
       static let tmdbAPIKey = "TU_API_KEY_DE_TMDB"
   }
   ```
   *(Este archivo está en `.gitignore` y nunca se sube a Git).*
4. Abre `MoviesApp/MoviesApp.xcodeproj` en **Xcode**, selecciona un simulador de iPhone (o tu iPhone físico con tu *Personal Team* en *Signing & Capabilities*) y ejecuta con **⌘R**.

---

## 📋 Especificaciones (SDD)

Todas las funcionalidades están documentadas en [`specs/README.md`](specs/README.md). Para agregar una nueva feature, crea una spec a partir de [`specs/_template.md`](specs/_template.md) y sigue las guías en [`AGENTS.md`](AGENTS.md).
