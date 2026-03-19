# Stories

SwiftUI (Swift 6) implementation of a stories experience with infinite pagination, persisted playback state, fullscreen playback, and like persistence.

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
  - Seen profiles after all items in a profile are viewed
  - Liked story items
  - Last viewed item index per profile, so reopening resumes from the first unseen item
- Story progress only advances after the current image finishes loading or resolves to an error state

## Requirement Checklist

- Story list screen with infinite pagination: implemented
- Explicit seen/unseen state in list and viewer: implemented
- Story viewer navigation and interactions (tap/hold/swipe): implemented
- Like/unlike per story item: implemented
- State persistence across app sessions: implemented via `UserDefaults`

## Architecture

- `StoryRepository` provides paginated data (`DemoStoryRepository`)
- `StoryListViewModel` handles pagination, seen state refresh, and viewer presentation state creation
- `StoryViewerViewModel` handles story playback state, per-profile progress, and navigation logic
- `StoryStateStoring` protocol abstracts async story state access for MVVM-friendly dependency injection
- `StoryStateStore` (`actor`) manages persisted UI state via `UserDefaults`
- `StoryListView` and `StoryViewerView` are UI layers with minimal business logic

## Data Source

- Deterministic remote image URLs from `picsum.photos` seeds
- Same profile/story content is generated on each app launch
- Images are fetched remotely (not bundled static assets)
- Remote image loading uses an in-memory cache backed by `URLCache`
- Concurrent requests for the same image URL are deduplicated in the shared remote image pipeline

## Why This Design

- Keeps core logic testable and modular under a short timebox
- Avoids over-engineering while still showing separation of concerns
- Prioritizes smooth UX and predictable state behavior

## Limitations / Tradeoffs

- No dedicated offline mode beyond cached remote images
- No backend sync (local persistence only)

## Testing

- Unit tests live in `StoriesTests`
- Core coverage:
  - `StoryListViewModel`: one-time initial load, pagination threshold, seen state sync, and viewer presentation state creation
  - `StoryViewerViewModel`: start index clamping, resume from the first unseen item, seen marking only after profile completion, forward/backward navigation, pause behavior, loading-gated progress, and like toggle
  - `StoryStateStore`: `UserDefaults` persistence across reinit for seen, liked, and last-viewed-item states
- Run from terminal:
  - Build tests only: `xcodebuild build-for-testing -scheme Stories -destination 'generic/platform=iOS Simulator' -derivedDataPath /tmp/StoriesDerivedData`
  - Run tests: `xcodebuild test -scheme Stories -destination 'platform=iOS Simulator,name=iPhone 16'`
  - If destination differs locally, check available simulators: `xcodebuild -scheme Stories -showdestinations`

## Run

1. Open `Stories.xcodeproj`
2. Build and run the `Stories` scheme on iOS Simulator
