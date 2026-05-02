# Feed — iOS (SwiftUI)

A vertical short video feed built with SwiftUI, AVFoundation and Clean Architecture (MVVM).

---

## Setup

### Prerequisites
- Xcode 15.2+
- iOS 16+ deployment target

### Steps

1. Open the project in Xcode
3. Select an iPhone simulator → **⌘R**

---

## Project Structure

```
Feed/
├── App/
│   └── FeedApp.swift          ← @main entry point, injects DependencyContainer
│
├── Core/
│   ├── Network/
│   │   ├── AppConfig.swift              ← API key + base URL configuration
│   │   ├── DependencyContainer.swift    ← Manual DI — wires the full object graph
│   │   ├── NetworkClient.swift          ← URLSession async/await wrapper, auth header, NetworkError
│   │   └── PexelsEndpoint.swift         ← Type-safe URL builder for Pexels API
│   ├── Data/Local/
│   │   └── LikeStore.swift              ← Swift actor wrapping UserDefaults for like persistence
│   └── Utils/
│       └── VideoPlayerPool.swift        ← Pool of 3 AVPlayer instances with LRU eviction
│
├── Features/
│   ├── Feed/
│   │   ├── Data/
│   │   │   ├── Remote/DTOs/
│   │   │   │   ├── PexelsVideoDTO.swift ← Decodable DTOs (convertFromSnakeCase)
│   │   │   │   └── VideoMapper.swift    ← DTO → Domain: quality selection, username formatting
│   │   │   └── Repository/
│   │   │       └── VideoRepositoryImpl.swift ← Fetches from API, merges local like state
│   │   ├── Domain/
│   │   │   ├── Models/
│   │   │   │   └── Video.swift          ← Video + Creator domain models
│   │   │   ├── Repository/
│   │   │   │   └── VideoRepository.swift ← Protocol — the dependency inversion boundary
│   │   │   └── UseCases/
│   │   │       ├── GetVideosUseCase.swift   ← Multi-page fetch (80/page), partial result tolerance
│   │   │       └── ToggleLikeUseCase.swift  ← Delegates toggle to repository
│   │   └── Presentation/
│   │       ├── State/
│   │       │   └── FeedUiState.swift    ← loading / success / error enum
│   │       ├── ViewModels/
│   │       │   └── FeedViewModel.swift  ← @MainActor ObservableObject, optimistic like toggle
│   │       └── Views/
│   │           ├── FeedView.swift       ← TabView(.page) vertical pager
│   │           ├── VideoFeedItemView.swift ← Full-screen cell: player, overlays, like/comment/share
│   │           └── VideoPlayerView.swift   ← UIViewRepresentable wrapping AVPlayerLayer
│   │
│   └── Profile/
│       ├── Domain/Models/
│       │   └── UserProfile.swift        ← UserProfile domain model
│       └── Presentation/
│           ├── ViewModels/
│           │   ├── ProfileUiState.swift  ← loading / success / error enum
│           │   └── ProfileViewModel.swift ← Fetches videos, assembles mock profile stats
│           └── Views/
│               └── ProfileView.swift    ← Avatar, bio, stats row, video list
│
└── Navigation/
    └── ContentView.swift                ← Root TabView (Feed / Profile), tab bar styling
```

---

## Architecture

### Pattern: MVVM + Clean Architecture

Dependencies flow strictly inward — the domain layer has zero imports of SwiftUI, AVFoundation, or any networking type.

```
View → ViewModel (ObservableObject) → UseCase → Repository (protocol)
                                                      ↓               ↓
                                              NetworkClient    LikeStore (actor)
```

### Key Design Decisions

| Concern | Choice | Rationale |
|---|---|---|
| UI | SwiftUI | Declarative, concise, native on modern iOS |
| Architecture | MVVM + Clean | Testable; domain has zero framework imports |
| Video playback | AVFoundation / AVPlayer | Apple-native, no third-party dependency |
| Vertical paging | `TabView(.page)` | Native momentum scroll, no extra dependencies |
| DI | Manual `DependencyContainer` | No third-party lib; explicit, readable, fully mockable |
| Concurrency | Swift Concurrency (`async/await`, `actor`) | Structured; no callback pyramids |
| Local persistence | `UserDefaults` via Swift `actor` (`LikeStore`) | Simple and safe for like toggles |
| Image loading | `AsyncImage` | Built-in, zero dependencies |

---

## Video Feed Performance

### AVPlayer Pool

`VideoPlayerPool` keeps a maximum of **3 AVPlayer instances** alive at any time:

- Cell appears → `player(for:url:)` retrieves or creates a pooled player
- Cell disappears → `release(videoId:)` pauses, clears the item, returns player to pool
- All players are paused when the app enters the background via `NotificationCenter`
- Never more than 3 players initialised at once — prevents memory pressure from 200 simultaneous players

### Pagination

`GetVideosUseCase.execute(totalCount: 200)` fetches across multiple Pexels pages (max 80/request). If a page beyond the first fails, it returns the videos already collected rather than failing the whole load.

---

## Like Persistence

Likes are stored in `UserDefaults` via a Swift `actor` (`LikeStore`) for thread safety. The `FeedViewModel` applies an **optimistic update** pattern:

1. Like state toggled immediately in the ViewModel (no visible lag)
2. `ToggleLikeUseCase` persists the new state to `LikeStore` asynchronously
3. Confirmed state synced back; reverted on error

---

## Tradeoffs & Known Limitations

- **`UserDefaults` for likes** — sufficient for this scale; production would use Core Data or GRDB with proper migrations
- **Manual DI** — explicit and readable but not auto-wired; a DI framework would reduce boilerplate at the cost of an added dependency
- **Profile videos are a random subset** — Pexels has no user-scoped video endpoint; a real backend would return user-specific content
- **No offline metadata cache** — video metadata is re-fetched on every launch; a Core Data cache layer would fix this

---
