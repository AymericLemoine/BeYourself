# BeYourself — iOS Case Study

> Codebase conventions for the BeReal Product Engineer case study. iOS app implementing one retention-focused feature end-to-end. See `design-system.md` for visual reference; this file owns code conventions.

## Stack

- **Language**: Swift 5.10+
- **UI**: SwiftUI (iOS 17+ target)
- **Reactive**: Combine (use sparingly — prefer `@Observable` / async-await where it fits; reach for Combine for streams, debouncing, multi-subscriber pipelines)
- **Architecture**: **MVVM + Coordinator**
- **Data**: Mock JSON bundled in the app — no real backend. Random images via picsum.photos or similar
- **Dependencies**: Swift Package Manager only. No CocoaPods, no Carthage.
- **Testing**: XCTest. Test ViewModels and Coordinators (logic layer). Views are not unit-tested — they're validated visually via the prototype + screen recording.

## Architecture: MVVM + Coordinator

**Strict layering** — each layer owns a single responsibility. A higher layer can know about a lower one; never the reverse.

```
Coordinator  →  ViewModel  →  Service (mock data)  →  Model
     ↓
   View (SwiftUI)
```

- **Coordinator**: owns navigation. Creates ViewModels, injects their dependencies, decides what to show next. Coordinators are referenced by Views via `@EnvironmentObject` or passed in init. Coordinators are testable (no UIKit imports beyond what's necessary).
- **ViewModel**: owns the state and logic for one View. Exposes `@Published` state, accepts inputs via methods. Knows nothing about navigation — it asks the Coordinator (via a closure or a delegate-style protocol passed in init) when navigation needs to happen. Pure Swift; no SwiftUI imports.
- **View**: SwiftUI struct. Binds to its ViewModel's `@Published` state. No business logic. Calls ViewModel methods on user input.
- **Service**: loads/saves data. For this project, all services load from bundled JSON. Services are protocols with mock implementations.
- **Model**: plain `struct`s, `Codable`, `Equatable` where useful, `Identifiable` where listed.

## Conventions

### Naming
- ViewModels: `<Feature>ViewModel` (e.g., `FeedViewModel`)
- Coordinators: `<Feature>Coordinator` (e.g., `AppCoordinator`, `FeedCoordinator`)
- Views: `<Feature>View` (e.g., `FeedView`)
- Services: protocol `<Domain>Service`, mock impl `Mock<Domain>Service` (e.g., `PostService` / `MockPostService`)
- Models: singular noun (e.g., `Post`, not `PostModel`)

### Modular layout (SPM)

The project is split into three local Swift packages under `Packages/` plus the app target. Dependency direction is strictly downward — no upward or sideways imports.

```
App  →  DesignSystem
     ↘  API  →  Models
```

```
BeYourself/                          # Xcode project root
├── BeYourself.xcodeproj
├── BeYourself/                      # App target — features, coordinators, app entry
│   ├── App/                         # @main + AppCoordinator
│   ├── Coordinators/                # Feature coordinators
│   └── Features/                    # One folder per feature
│       └── <Feature>/
│           ├── <Feature>View.swift
│           ├── <Feature>View+Preview.swift
│           ├── <Feature>ViewModel.swift
│           └── Components/
│               ├── <SubView>.swift
│               └── <SubView>+Preview.swift
├── BeYourselfTests/                 # App-target tests (ViewModels, Coordinators)
└── Packages/
    ├── Models/                      # Pure Codable structs. NO deps.
    │   └── Sources/Models/
    ├── API/                         # Service protocols + mock impls + JSON. Depends on Models.
    │   └── Sources/API/
    │       ├── Services/            # PostService, FriendService, ...
    │       ├── Mocks/               # MockPostService, ...
    │       └── Resources/MockData/  # *.json (loaded via Bundle.module)
    └── DesignSystem/                # SwiftUI mirror of the Figma DS. NO deps.
        └── Sources/DesignSystem/
            ├── Tokens/              # BRColors, BRTypography, BRSpacing, BRRadius
            └── Components/          # BRButton, BRAvatar, BRListRow, ... (+ +Preview files)
```

**Why this split**
- **Models** stays dep-free so it can be referenced by both API and any future package without dragging in mocks or fixtures.
- **API** ships its own `Resources/MockData/` so mocks are self-contained — the app target doesn't touch JSON files directly. Load via `Bundle.module.decode("file.json")`.
- **DesignSystem** is portable: zero domain knowledge, zero models. Could be dropped into another project unchanged.

**Wiring a new package into Xcode**: File → Add Package Dependencies → Add Local → point at `Packages/<Name>`. Then add the library product to the app target's "Frameworks, Libraries, and Embedded Content".

**File-per-View rule** — every SwiftUI view (feature views, sub-components, design system components) lives in its own file. Do NOT declare multiple `View` types in the same file, even small private subviews. If a view starts to need an inline helper view, give it its own file in a sibling `Components/` folder.

**Preview-per-View rule** — every view file has a companion `<ViewName>+Preview.swift` file containing `#Preview` macros covering the relevant states. Pull preview data from a `PreviewData` namespace or static fixtures on the model (e.g. `Post.fixture`). Do not put `#Preview` macros in the main view file — keep them separate so the main file stays focused on the view definition.

Prefix design system components with `BR` to avoid colliding with SwiftUI primitives (`Button`, `Image`, etc.).

### Design system tokens

Live in the `DesignSystem` package, mirroring the Figma tokens 1:1. All public, prefixed `BR` to avoid collisions:
- `Color.brBgPrimary`, `Color.brTextSecondary`, etc.
- `BRTypography.bodyEmphasized` — exposed as `View` modifier: `.brText(.bodyEmphasized)`
- `BRSpacing.md` (16), `BRSpacing.lg` (24), …
- `BRRadius.lg` (16), `BRRadius.pill` (.infinity)

Never hardcode a hex value, font size, padding, or corner radius inside a feature view. Always `import DesignSystem` and pull from tokens.

### Swift code style

Two rules enforced project-wide:

**1. Explicit `self.` for every instance member access.**

Inside a type's methods, init bodies, and computed properties, refer to stored properties and methods through `self.`. Locals and parameters stay bare. This makes "is this an instance member or a local?" answerable at a glance, prevents accidental shadowing, and keeps diffs honest.

```swift
// ✅
public struct BRVibePill: View {
    private let vibe: Vibe?
    private let action: () -> Void

    public var body: some View {
        Button(action: self.action) {
            HStack(spacing: 6) {
                if let vibe = self.vibe {
                    BRVibeIcon(vibe, size: 14)
                    Text(vibe.displayName)
                }
            }
            .overlay(Capsule().strokeBorder(self.borderColor, lineWidth: 1))
        }
    }

    private var borderColor: Color {
        guard let vibe = self.vibe else { return Color.white.opacity(0.18) }
        return vibe.color.opacity(0.6 * vibe.swatchOpacity)
    }
}

// ❌ Bare property access
public var body: some View {
    Button(action: action) { ... }       // action is an instance prop — write self.action
}
```

Exceptions: `static`/`enum` contexts (no `self` instance), property wrappers' projected access (`$foo` is unambiguous), and trailing closure parameters by convention (`$0`).

**2. Use `guard` for early exit.**

When a precondition must hold for the rest of a function/computed property to make sense, write `guard ... else { return }` at the top. Don't nest the happy path inside `if let`/`if`. Bail out first, then run linearly.

```swift
// ✅
func openPost(_ post: Post?) {
    guard let post else { return }
    self.coordinator.show(post)
}

private var borderColor: Color {
    guard let vibe = self.vibe else { return Color.white.opacity(0.18) }
    return vibe.color.opacity(0.6 * vibe.swatchOpacity)
}

// ❌ Nested happy path
func openPost(_ post: Post?) {
    if let post = post {
        self.coordinator.show(post)
    }
}
```

Pair `guard` with multi-condition lists (`guard let a, let b, condition else { return }`) when several invariants block the rest of the method.

### Iconography

**Use SF Symbols as the default image library.** Render via `Image(systemName:)` — no asset shipping, no licensing concerns, automatic vector scaling, color inheritance from `foregroundStyle`, system-tinted in Dynamic Island / SharePlay / Spotlight.

- Token a symbol on the model: e.g. `Vibe.systemSymbol` returns `"leaf.fill"` for `.chill`. Consumers render `Image(systemName: vibe.systemSymbol)` — never hardcode the symbol name in a view.
- For semantic iconography (verified badge, tab bar, banner icons), pick the closest SF Symbol that matches the Figma spec. List the chosen symbol next to the emoji fallback in the relevant model property's doc comment.
- Keep an `emoji: String` fallback property on the model only as the VoiceOver-friendly text fallback — never render it in a view (use SF Symbols).
- Reach for custom illustrations only when SF Symbols can't express the design intent (full illustrations, branded mascots, photo-realistic art). Those go in `DesignSystem/Resources/Illustrations.xcassets/`.
- Animation: SF Symbols 5 effects (`.symbolEffect(.bounce)`, `.symbolEffect(.pulse)`, etc.) cover most needs in iOS 17+. Use Lottie only when you need timeline-based animation (`BRLottieView`).

### ViewModels

**Each ViewModel exposes a single `State` enum that the View renders directly.** The View is a pure function of `state` — `switch viewModel.state` produces the entire UI. No scattered `@Published` flags for `isLoading`, `errorMessage`, `posts` — one source of truth.

```swift
@MainActor
final class FeedViewModel: ObservableObject {
    enum State: Equatable {
        case idle
        case loading
        case loaded([Post])
        case empty
        case error(String)
    }

    @Published private(set) var state: State = .idle

    private let postService: PostService
    private let onOpenPost: (Post) -> Void   // coordinator hook

    init(postService: PostService, onOpenPost: @escaping (Post) -> Void) {
        self.postService = postService
        self.onOpenPost = onOpenPost
    }

    func load() async {
        state = .loading
        do {
            let posts = try await postService.fetchFeed()
            state = posts.isEmpty ? .empty : .loaded(posts)
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    func openPost(_ post: Post) { onOpenPost(post) }
}
```

Corresponding View renders the state:

```swift
struct FeedView: View {
    @ObservedObject var viewModel: FeedViewModel

    var body: some View {
        switch viewModel.state {
        case .idle, .loading: ProgressView()
        case .loaded(let posts): FeedList(posts: posts, onTap: viewModel.openPost)
        case .empty: EmptyStateView()
        case .error(let message): ErrorView(message: message, retry: { Task { await viewModel.load() } })
        }
    }
}
```

Rules:
- `@MainActor` on every ViewModel
- `final class : ObservableObject`
- **State as a single `enum`** — every screen the user can see corresponds to a case. Make it `Equatable` so it's easy to assert in tests.
- `state` is `@Published private(set)` — Views read it, only the ViewModel mutates it
- Navigation via injected closures or a delegate protocol — NEVER import SwiftUI/`NavigationPath` into a ViewModel
- All async work via `async`/`await`. Use `Task { await ... }` from view actions.

### Coordinators
```swift
@MainActor
final class FeedCoordinator: ObservableObject {
    @Published var path = NavigationPath()
    @Published var sheet: Sheet?
    enum Sheet: Identifiable { case postDetail(Post); var id: String { ... } }

    private let services: ServiceContainer

    init(services: ServiceContainer) { self.services = services }

    func makeFeedView() -> some View {
        let vm = FeedViewModel(postService: services.post, onOpenPost: { [weak self] in
            self?.sheet = .postDetail($0)
        })
        return FeedView(viewModel: vm)
    }
}
```

Rules:
- Coordinators own `NavigationPath`/`sheet`/`fullScreenCover` state
- Coordinators construct ViewModels and wire their navigation callbacks
- One root `AppCoordinator`; feature coordinators created by it as needed
- Use a `ServiceContainer` (plain struct) for DI — passed top-down

### Mock services

Live in the `API` package. Each domain gets a public protocol + a `Mock*` implementation that loads from `Resources/MockData/*.json` via `Bundle.module.decode(_:)` (the helper is already in the API package).

```swift
// Packages/API/Sources/API/Services/PostService.swift
import Models

public protocol PostService {
    func fetchFeed() async throws -> [Post]
}

// Packages/API/Sources/API/Mocks/MockPostService.swift
public final class MockPostService: PostService {
    public init(latency: Duration = .milliseconds(300)) { self.latency = latency }
    private let latency: Duration

    public func fetchFeed() async throws -> [Post] {
        try await Task.sleep(for: latency)
        return try Bundle.module.decode("feed.json")
    }
}
```

JSON files go in `Packages/API/Sources/API/Resources/MockData/`. The package's `Package.swift` already declares `.process("Resources/MockData")` so they're bundled automatically.

## Testing

- **Test what**: every ViewModel and every Coordinator
- **Don't test**: SwiftUI Views, design system primitives, models (Codable conformance is implicitly tested by services consuming them)
- **Naming**: `<Type>Tests.swift` → `func test_<methodOrScenario>_<expectation>()`
- **Mocks**: hand-roll `Spy`/`Stub` implementations of service protocols. No mocking framework.
- **Async tests**: use `async` test methods + `await`; avoid `XCTestExpectation` unless testing a Combine pipeline.
- **Coordinator tests**: assert that the correct navigation state mutation happened when a callback fires (e.g., `coordinator.sheet == .postDetail(expected)`).

```swift
@MainActor
final class FeedViewModelTests: XCTestCase {
    func test_load_setsLoadedState_whenServiceReturnsPosts() async {
        let stub = StubPostService(result: .success([.fixture()]))
        var opened: Post?
        let sut = FeedViewModel(postService: stub, onOpenPost: { opened = $0 })

        await sut.load()

        guard case .loaded(let posts) = sut.state else {
            return XCTFail("expected .loaded, got \(sut.state)")
        }
        XCTAssertEqual(posts.count, 1)
    }
}
```

## Build & test

```bash
# App target
xcodebuild -project BeYourself.xcodeproj -scheme BeYourself -destination 'platform=iOS Simulator,name=iPhone 15 Pro' build
xcodebuild -project BeYourself.xcodeproj -scheme BeYourself -destination 'platform=iOS Simulator,name=iPhone 15 Pro' test

# Individual packages (faster iteration, no simulator needed)
cd Packages/Models       && swift build && swift test
cd Packages/API          && swift build && swift test
cd Packages/DesignSystem && swift build && swift test
```

## Out of scope (do not add unless asked)

- Networking layer / URLSession
- Persistence / SwiftData / CoreData
- Real authentication
- Push notifications
- Analytics SDKs (events are described in the tracking plan deliverable, not implemented)
- Localization beyond the strings actually shown in the feature
