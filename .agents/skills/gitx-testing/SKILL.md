---
name: gitx-testing
description: Design and run XCTest verification for GitX behavior changes, bug fixes, and Objective-C-to-Swift migrations.
---

# GitX Testing

Use this skill whenever changing GitX behavior, fixing a bug, adding or reviewing tests, diagnosing a test failure, or preparing an Objective-C-to-Swift conversion. The `hbmartin/gitx` fork is a reference for gradual, test-first migration; use this checkout's tests, `Makefile`, Xcode scheme, and CI workflow as the source of truth.

## Before editing

1. Read `.github/copilot-instructions.md` and inspect `git status`; preserve unrelated work.
2. Inspect `Makefile`, `.github/workflows/BuildPR.yml`, and `GitX.xcodeproj/xcshareddata/xcschemes/GitX.xcscheme` for the current test commands and target selection. Do not assume plans, scripts, baselines, or dependencies that are not present in this repository.
3. Find the narrowest existing XCTest target and test seam. Prefer observable behavior and deterministic local fixtures over private call sequences or network/user-specific state.
4. For an Objective-C-to-Swift conversion, also follow `.agents/skills/convert-objective-c-to-swift/SKILL.md`.

## Test-first workflow

- If meaningful coverage is missing, add characterization tests for the current behavior before changing production code. Cover the relevant success, failure, and boundary cases.
- Run those tests against the current implementation. Add the regression expectation, confirm it fails for the intended reason, implement the smallest fix, and rerun until it passes.
- Prefer Swift XCTest for new tests when the production API bridges cleanly; keep Objective-C XCTest for exceptions, non-bridging C/macros, private declarations, or disproportionate interop churn.
- Do not convert existing Objective-C test files merely because they are touched. Prefer Swift XCTest for new tests when the production API bridges cleanly; keep Objective-C XCTest for exceptions, non-bridging C/macros, private declarations, or disproportionate interop churn.
- Prefer decision/value-level tests, then focused app-hosted AppKit tests, then UI tests for critical end-to-end workflows. UI tests should wait for observable state rather than fixed sleeps.
- Do not add a test or analysis dependency without explicit approval.

## Verification in this repository

- Run focused tests with the matching Makefile target and architecture, for example `make unit-test ARCH=x86_64` or `make ui-test ARCH=arm64`.
- Run `make all-tests` when both unit and UI targets are relevant. Use the CI workflow as the reference for screenshot tests and their required inputs.
- Preserve and exercise both `x86_64` and `arm64`; CI unit tests run on both architectures. Do not treat an arm64-only result as proof of Intel compatibility.
- Keep the macOS 13 deployment target and universal builds. Check the actual Xcode build settings and CI matrix when changing project configuration.
- Inspect test failures and result bundles; do not lower test expectations or platform support just to obtain a passing run.

## Report

Summarize tests added and behavior protected, focused and broader checks run, architecture(s) verified, and any risk-specific check not run with the reason.
