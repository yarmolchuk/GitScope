# GitScope

A SwiftUI iOS application for browsing GitHub user profiles and their repositories.

## Project Overview

GitScope allows users to:
- Add GitHub users by their login
- View user profiles with avatars
- Browse repositories for each user with pagination
- Search and filter repositories by name or description

The app uses the public GitHub REST API without authentication, which means it's subject to rate limiting (60 requests/hour per IP).

## Requirements

| Requirement | Version |
|-------------|---------|
| iOS | 15.0+ |
| Xcode | 15.0+ |
| Swift | 5.9+ |

## Tech Stack

| Category | Technology |
|----------|------------|
| UI Framework | SwiftUI |
| Architecture | MVVM + Clean Architecture |
| Concurrency | Swift Concurrency (async/await, Actor) |
| Reactive | Combine |
| Dependency Injection | [swift-dependencies](https://github.com/pointfreeco/swift-dependencies) |
| Collections | [swift-identified-collections](https://github.com/pointfreeco/swift-identified-collections) |
| Pattern Matching | [swift-case-paths](https://github.com/pointfreeco/swift-case-paths) |

## Architecture

The project follows **MVVM with Clean Architecture** principles, organized into distinct layers:

```
┌─────────────────────────────────────────────────────────┐
│                   Presentation Layer                     │
│         Views (SwiftUI) ←→ ViewModels (Observable)      │
└─────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────┐
│                     Domain Layer                         │
│              Entities + DTOs + Protocols                │
└─────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────┐
│                      Data Layer                          │
│                   GitHubRepository                       │
└─────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────┐
│                 Infrastructure Layer                     │
│               HTTPClient (Actor-based)                  │
└─────────────────────────────────────────────────────────┘
```

### Key Design Decisions

- **Actor-based HTTPClient**: Thread-safe networking using Swift's actor model
- **Protocol-based Repository**: `GitHubRepositoryProtocol` enables easy mocking for tests
- **Dependency Injection**: Point-Free's Dependencies library for compile-time safe DI
- **Route-based Navigation**: ViewModels expose navigation state via `Route` enums

### Dependency Injection

Dependencies are registered in `Dependencies.swift`:

```swift
@Dependency(\.gitHubRepository) var gitHubRepository
```

## Project Structure

```
GitScope/
├── Application/
│   ├── GitScopeApp.swift           # App entry point
│   └── Dependencies/
│       └── Dependencies.swift       # DI container registration
│
├── Presentation/
│   ├── Views/
│   │   ├── UsersListView.swift     # Main user list
│   │   ├── AddUserView.swift       # Add user form
│   │   ├── UserRowView.swift       # User list row
│   │   ├── UserRepositoriesView.swift
│   │   └── RepositoryRowView.swift
│   ├── ViewModels/
│   │   ├── UsersListViewModel.swift
│   │   ├── AddUserViewModel.swift
│   │   ├── UserRowViewModel.swift
│   │   └── UserRepositoriesViewModel.swift
│   └── Helpers/
│       └── SwiftUIHelpers.swift    # View modifiers & extensions
│
├── Domain/
│   ├── Entities/
│   │   ├── User.swift              # GitHubUser model
│   │   └── Repository.swift
│   └── DTOs/
│       ├── GitHubUserDTO.swift     # API response mapping
│       └── RepositoryDTO.swift
│
├── Data/
│   └── GitHub/
│       ├── GitHubRepository.swift  # Repository implementation
│       ├── GitHubEndpoint.swift    # API endpoints
│       └── GitHubError.swift       # Domain errors
│
└── Infrastructure/
    └── Networking/
        ├── HTTPClient.swift        # Actor-based HTTP client
        ├── HTTPClientType.swift    # Protocol
        ├── HTTPClientError.swift   # Error types
        ├── HTTPMethod.swift
        ├── Endpoint.swift          # Protocol
        ├── ErrorResolver.swift
        └── RetryConfiguration.swift
```

## UI & Navigation

### Navigation Flow

```
UsersListView
    │
    ├── [+] → AddUserView (sheet)
    │
    └── [tap row] → UserRepositoriesView (push)
```

### State Management

ViewModels use `@Published` properties with a unified `LoadingState` enum:

```swift
enum LoadingState: Equatable {
    case idle
    case loading
    case refreshing
    case loadingMore
    case success
    case failure(String)
}
```

### Navigation State

Navigation is managed through route enums in ViewModels, unwrapped using CasePaths:

```swift
enum Route: Equatable {
    case add(AddUserViewModel)
    case row(id: UserRowViewModel.ID, route: UserRowViewModel.Route)
}
```

## Data Flow

```
User Action
    │
    ▼
ViewModel (async method)
    │
    ▼
GitHubRepository.fetch*()
    │
    ▼
HTTPClient.makeRequest() ─── [retry logic]
    │
    ▼
GitHub API Response
    │
    ▼
DTO Decoding → Domain Mapping
    │
    ▼
@Published property update
    │
    ▼
SwiftUI View re-render
```

### Search Implementation

Repository search uses Combine with debouncing:

```swift
$searchQuery
    .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
    .removeDuplicates()
    .sink { [weak self] _ in
        self?.applyFilters()
    }
    .store(in: &cancellables)
```

## Networking

### HTTPClient

Thread-safe actor implementation with:

- Automatic retry with exponential backoff and jitter
- Configurable retry strategy
- Comprehensive error mapping
- Logging via `os.log`

### Retry Configuration

```swift
RetryConfiguration(
    maxAttempts: 3,
    baseDelay: 1.0,           // seconds
    maxDelay: 10.0,           // seconds
    backoffMultiplier: 2.0,
    retryableStatusCodes: [408, 429, 500, 502, 503, 504]
)
```

### GitHub API Endpoints

| Endpoint | Description |
|----------|-------------|
| `GET /users/{login}` | Fetch user profile |
| `GET /users/{login}/repos` | Fetch user repositories (paginated) |

### Error Handling

Errors flow through three layers:

1. **HTTPClientError**: Network-level errors (timeout, unauthorized, rate limited, etc.)
2. **GitHubError**: Domain-specific errors (userNotFound, rateLimitExceeded)
3. **User-friendly messages**: Displayed in the UI

## Persistence

Currently, the app does not persist data. All data is held in memory and fetched fresh on each session. Mock data is provided for SwiftUI Previews.

## Security

| Aspect | Status |
|--------|--------|
| Authentication | Not implemented (uses public API) |
| Keychain | Not used |
| SSL Pinning | Not implemented |
| Sensitive Data | No sensitive data stored |

**Note**: The GitHub API without authentication is limited to 60 requests per hour per IP address.

## Build & Run

### Clone and Open

```bash
git clone <repository-url>
cd GitScope
open GitScope.xcodeproj
```

### Dependencies

Swift Package Manager dependencies are resolved automatically by Xcode:

- `swift-identified-collections` (1.1.1)
- `swift-case-paths` (1.7.1)
- `swift-dependencies` (1.9.4)

### Run

1. Select the `GitScope` scheme
2. Choose a simulator or device (iOS 15+)
3. Press `Cmd + R` or click Run

### Tests

```bash
# Run unit tests
xcodebuild test -scheme GitScope -destination 'platform=iOS Simulator,name=iPhone 15'
```

**Note**: Test files exist but contain only boilerplate. Test implementation is pending.

---

## Known Limitations

- No data persistence (in-memory only)
- No GitHub authentication (60 req/hour rate limit)
- No image caching (avatars reload on scroll)
- No accessibility support (VoiceOver, Dynamic Type)
- iPhone-optimized layout only
