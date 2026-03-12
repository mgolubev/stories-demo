# Stories

SwiftUI implementation of a stories experience with infinite pagination, seen/unseen state, fullscreen playback, and like persistence.

## Implemented Features

- Infinite paginated stories list (data repeats deterministically by design)
- Explicit seen/unseen visual state for each profile
- Fullscreen story viewer with:
  - Tap left/right to navigate previous/next story
  - Auto progression through story items
  - Press and hold to pause progression
  - Swipe down to dismiss
  - Like/unlike current story item
- State persistence across app sessions:
  - Seen profiles
  - Liked story items

## Architecture

- `StoryRepository` provides paginated data (`DemoStoryRepository`)
- `StoryListViewModel` handles pagination and prefetch logic
- `StoryViewerViewModel` handles story playback state and navigation logic
- `StoryStateStoring` protocol abstracts story state access for MVVM-friendly dependency injection
- `StoryStateStore` (`ObservableObject`) manages persisted UI state via `UserDefaults`
- `StoryListView` and `StoryViewerView` are UI layers with minimal business logic

## Data Source

- Deterministic remote image URLs from `picsum.photos` seeds
- Same profile/story content is generated on each app launch
- Images are fetched remotely (not bundled static assets)

## Why This Design

- Keeps core logic testable and modular under a short timebox
- Avoids over-engineering while still showing separation of concerns
- Prioritizes smooth UX and predictable state behavior

## Limitations / Tradeoffs

- No offline caching layer beyond system URL caching
- No backend sync (local persistence only)

## Run

1. Open `Stories.xcodeproj`
2. Build and run the `Stories` scheme on iOS Simulator
