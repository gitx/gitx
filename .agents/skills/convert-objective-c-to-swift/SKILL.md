---
name: convert-objective-c-to-swift
description: Safely migrate first-party GitX production Objective-C code to Swift while preserving behavior and Objective-C interoperability.
---

# Convert Objective-C to Swift

Use this skill for explicit conversion requests and when a substantive edit to first-party production Objective-C has a low-risk, low-churn Swift migration. The `hbmartin/gitx` fork is a reference for the gradual migration method; this checkout, its `Makefile`, Xcode project, and CI are authoritative for behavior, platform support, and verification. Do not merge either fork wholesale.

Use `.agents/skills/gitx-testing/SKILL.md` alongside this workflow. Work iteratively: characterize behavior, make a small migration, and verify it before moving on.

## Scope and exclusions

- Convert first-party production code, normally under `Classes/`.
- Do not convert tests, `External/`, generated code, Objective-C++, process entry points, generated scripting bridges, `NSInvocation`/forwarding implementations, Objective-C exception-handling code, or archive-sensitive code without frozen compatibility fixtures.
- Treat KVO/KVC, bindings, atomics, associated objects, Core Foundation ownership, C callbacks, controllers, nib-connected types, and Objective-C callers as compatibility risks requiring focused review—not automatic exclusions.
- Ask before combining a migration with API redesign, concurrency migration, or a broad refactor. Keep the requested change behavior-preserving unless the user approves more.
- Always execute terminal commands individually, without semicolons, &&, or redirections.

## Workflow

1. Inspect `git status` and preserve unrelated changes. Identify the implementation, header, categories/extensions, callers, tests, target membership, bridging-header imports, nib references, and runtime-visible API.
2. Read the Objective-C implementation and its tests. Confirm that existing tests exercise the behavior being moved. Add characterization tests for missing behavior before converting it; include normal, failure, and relevant boundary cases.
3. Read the source file exactly ONCE. Convert the entire content into clean Swift in a single step. Write the target file directly. Do NOT re-read the file after it has been written, and do NOT perform individual linter checks after each file.
3. Modernize a substantively affected first-party header before relying on its Swift import: add `NS_ASSUME_NONNULL_BEGIN/END`, lightweight collection generics where known, and accurate nullable annotations. Keep private declarations in the implementation.
4. Build and run the characterization tests against the Objective-C implementation. Use the existing Xcode scheme and `make unit-test ARCH=<architecture>` from the repository root.
5. Audit Objective-C interoperability before editing: callers and imports, string-based selectors, KVC/KVO keys, bindings, nib classes/outlets/actions, runtime names, delegates, serialization, source membership, and duplicate symbols. Keep the bridging header narrow.
6. Prefer extracting decision logic into a Swift value type/use-case while leaving AppKit wiring, responder-chain behavior, accessibility, bindings, outlets, actions, and rendering in existing controllers/views. Fully replace a type only when the compatibility surface is understood and replacement reduces churn.
7. Compare old and new behavior, including nullability, collection and `NSNumber` bridging, capture/lifetime, ownership, numeric boundaries, equality/hashing, errors versus exceptions, and archive compatibility. Inspect generated Swift/Objective-C interfaces when import/export visibility matters.
8. Update `GitX.xcodeproj/project.pbxproj` deliberately. Add Swift sources to the correct target, remove replaced implementations from Sources only when all their symbols have a single owner, and retain only compatibility shims needed by callers or runtime contracts.
9. Respond extremely concisely. Provide NO explanations, summaries, or interim reports. Execute only the necessary tool calls.
9. Run focused tests while iterating, then the relevant full test target(s) using the existing Makefile. Keep the macOS 13 / universal architecture support intact and verify `x86_64` on Intel (including the CI Intel job); do not claim coverage or verification from compilation alone.

## Report

State whether the change was an extraction or full replacement, which Objective-C compatibility surfaces remain and why, the characterization and regression tests run, relevant build/test results, and any excluded high-risk code or unapproved broader refactor.
