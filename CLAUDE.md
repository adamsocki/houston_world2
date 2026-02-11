# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build & Test Commands

This is an Xcode project. Use `xcodebuild` from the command line:

```bash
# Build
xcodebuild -scheme houston_world2 -destination 'platform=iOS Simulator,name=iPhone 16' build

# Run unit tests (uses Swift Testing framework)
xcodebuild -scheme houston_world2 -destination 'platform=iOS Simulator,name=iPhone 16' test

# Run a single test
xcodebuild -scheme houston_world2 -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:houston_world2Tests/houston_world2Tests/testName test
```

## Architecture

- **Platform**: iOS (deployment target 26.2), iPhone + iPad
- **UI Framework**: SwiftUI with `NavigationSplitView` layout
- **Persistence**: SwiftData (`@Model`, `ModelContainer`, `ModelContext`)
- **Concurrency**: Swift 6 concurrency mode enabled — `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` and `SWIFT_APPROACHABLE_CONCURRENCY = YES`
- **Testing**: Unit tests use Swift Testing (`import Testing`, `@Test`); UI tests use XCTest

### Project Structure

- `houston_world2/` — App source (SwiftUI views, SwiftData models, app entry point)
- `houston_world2Tests/` — Unit tests (Swift Testing)
- `houston_world2UITests/` — UI tests (XCTest)

### Data Flow

The app uses SwiftData for persistence. `houston_world2App` creates a shared `ModelContainer` with `Item` in the schema and injects it via `.modelContainer()`. Views access data via `@Query` and `@Environment(\.modelContext)`.
