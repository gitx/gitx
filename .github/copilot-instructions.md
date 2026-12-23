# GitHub Copilot Instructions for GitX

## Project Overview

GitX is a native macOS graphical client for the `git` version control system. It is built with Objective-C and Swift using Xcode, targeting macOS.

## Tech Stack

- **Language**: Objective-C (primary), Swift (secondary)
- **UI Framework**: AppKit (Cocoa)
- **Build System**: Xcode (`.xcodeproj` / `.xcworkspace`)
- **Git Integration**: Uses `libgit2` via the `ObjectiveGit` framework (in `External/`)
- **VCS**: Git

## Project Structure

- `Classes/` — Main application source code
  - `Controllers/` — View and window controllers (AppKit MVC pattern)
  - `git/` — Git model layer (`PBGitRepository`, `PBGitCommit`, `PBGitRef`, `PBGitIndex`, etc.)
  - `Views/` — Custom AppKit views
  - `Util/` — Utility helpers
- `External/` — Third-party dependencies (e.g., ObjectiveGit/libgit2)
- `Resources/` — App resources (nibs, icons, etc.)
- `GitXUITests/` — UI test targets
- `.github/workflows/` — CI workflows (GitHub Actions)

## Coding Conventions

- Follow existing Objective-C patterns with `PB`-prefixed class names for project classes
- Use `NS_ASSUME_NONNULL_BEGIN` / `END` and nullability annotations in headers
- Prefer AppKit APIs; avoid UIKit
- Swift files coexist with Objective-C via the bridging header `GitX-Bridging-Header.h`
- Use `.clang-format` settings for C/Objective-C formatting

## Swift Conversion and Testing

- Use `.agents/skills/convert-objective-c-to-swift/SKILL.md` for explicit conversions and when a substantive production Objective-C change can be migrated safely.
- Use `.agents/skills/gitx-testing/SKILL.md` when changing behavior, adding tests, or preparing a conversion.
- Migrate incrementally: characterize existing behavior first, make one focused change at a time, and avoid broad rewrites or redesigns.
- Treat this checkout's code, `Makefile`, Xcode project, and CI workflow as authoritative. `hbmartin/gitx` is a reference for the migration method, not a source to merge wholesale; port independent fixes or features one PR at a time with focused tests.
- Preserve the macOS 13 deployment target and both `x86_64` and `arm64` architectures. Do not skip Intel unit-test coverage.

## Key Concepts

- `PBGitRepository` is the central model representing an open git repository
- `PBGitCommit` represents a single git commit
- `PBGitIndex` manages the staging area
- `PBGitRef` represents git refs (branches, tags, remotes)
- The history graph is built by `PBGitGrapher` / `PBGitHistoryGrapher`
- The sidebar uses source-view items (e.g., `PBSourceViewGitBranchItem`)

## Build Requirements

- macOS with Xcode installed
- A `Dev.xcconfig` file at the project root with `DEVELOPMENT_TEAM` and `CODE_SIGN_IDENTITY` for local signing

## License

GPL version 2 — ensure any contributions are compatible.
