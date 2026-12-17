# Changelog

All notable changes to SwiftPickerKit will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.17.0] - 2026-12-17

### Added
- `multiSelection(prompt:items:initiallySelected:layout:newScreen:showSelectedItemText:)` opens a multi-selection list with some items already checked. It returns the checked items in list order, including `[]` when the user confirms with nothing checked. It returns `nil` when the user cancels, when an interrupt ends the prompt under `.finishAsCancelled`, or when `items` is empty. It always shows the list for one item, ignoring `SingleItemSelectionMode` and `assumeYes`. `NonInteractivePicker` returns `nil`
- `MockMultiSelectionOutcome.cancelled` and `wasCancelled` simulate quitting a multi-selection, and `MockSwiftPicker.capturedInitialSelections` records the indices of items that started checked. Both overloads share the `ScriptedPicker.make(multis:)` queue, where `.none` simulates confirming with nothing checked
- The `multi` demo command accepts `-p` or `--prechecked` to start with items checked and report cancellation separately from confirming an empty selection

### Changed
- **BREAKING** for custom `CommandLineSelection` conformers. Implement the `multiSelection` requirement with `initiallySelected:` and an `[Item]?` return type. Subclasses of `MockSwiftPicker` inherit it
- The multi-selection footer now explains that Space toggles items and `q` quits

## [0.16.0] - 2026-12-12

### Added
- `SingleItemSelectionMode` lets you choose between `.confirm` and `.showList` through `SwiftPicker(interruptBehavior:assumeYes:permissionSubmitMode:theme:singleItemMode:)`. Pass `.showList` to keep the previous one-row list
- The `single` and `multi` demo commands accept `--empty`, `--one`, and `--single-item-mode confirm|list`

### Changed
- With exactly one item, `SwiftPicker` now defaults to `.confirm` and asks `Select "<item>"?` with any two-column detail text. With `assumeYes: true`, it selects the item without asking. Mocks and `NonInteractivePicker` keep their previous one-item behavior
- Declining the confirmation returns `nil` from `singleSelection` or `[]` from `multiSelection`. Required selections throw `SwiftPickerError.selectionCancelled` for `requiredSingleSelection` without a flag hint and `PickerRequirementError.missingSelection` for the `flagHint:` overloads
- `requiredSingleSelection`, including its `flagHint:` overload, and `requiredMultiSelection(prompt:items:flagHint:)` now throw `PickerNoItemsError` before prompting on an empty list, including in mocks and `NonInteractivePicker`. Use the error's `prompt` to identify the selection

### Fixed
- On an empty list, `SwiftPicker` now returns `nil` from `singleSelection` or `[]` from `multiSelection` without drawing a picker. This prevents crashes when pressing Enter or rendering dynamic details

## [0.15.2] - 2026-11-27

### Added
- `StyledPickerItem` lets items choose their row style through `displayStyle: PickerTextStyle?`. Inactive rows use the style, the active row keeps it and adds an underline, and rows in the unfocused tree column are dimmed. Items that don't conform use the theme's default styling
- `PickerTextStyle` (color plus bold, dim, underline, with `.success`, `.warning`, `.failure`, `.muted`, `.standout`, and `.heading` presets) and `PickerColor` (16 named ANSI colors plus `.palette(UInt8)`)
- `PickerTheme` recolors markers, pointers, gray text, dividers, headers, breadcrumbs, and arrows; `PickerTheme.standard` matches the previous colors. Pass one through the new `SwiftPicker(interruptBehavior:assumeYes:permissionSubmitMode:theme:)`; existing initializers use `.standard`
- `SegmentedPickerItem` draws one row in several styles through `displaySegments: [PickerTextSegment]`, such as a red `failed` and a yellow `not fixed` in the same row. Segments are truncated across their combined width before styling, the active row underlines every segment, and unstyled segments fall back to the item's `displayStyle` or the theme's gray. Works in list and tree-navigation pickers
- `TreeNode.displayStyle` and `TreeNode(name:value:hasChildren:isSelectable:metadata:displayStyle:loadChildren:)`
- Pickers leave out colors when standard output isn't a terminal, `NO_COLOR` has a non-empty value, or `TERM` is `dumb`, while keeping bold, dim, and underline

### Changed
- The bundled API-reference skill and plugin are now named `swift-picker-kit` and live under `Skills/swift-picker-kit/`; use the new name and path when invoking or installing them
- Rows in the unfocused tree-navigation column are drawn dimmed in their own color instead of a flat gray

### Fixed
- Truncation, centering, and wrapping measure visible width, so styled text is no longer cut early, cut inside an escape sequence, or drawn off-center; a cut styled line ends with a style reset
- The tree breadcrumb is truncated before it is colored, so a long path no longer leaks its color or leaves a partial escape sequence

## [0.15.1] - 2026-11-21

### Fixed
- `browseDirectories(..., selectionType: .onlyFolders)` and `FileSystemNode.loadChildren()` under `.onlyFolders` no longer list files; previously files appeared as rows that could not be selected. `.onlyFiles` and `.filesAndFolders` still list both files and folders

## [0.15.0] - 2026-11-11

### Added
- `SwiftPicker(interruptBehavior:assumeYes:permissionSubmitMode:)` accepts `PermissionSubmitMode.immediate` to answer permission prompts with `y`/`Y` or `n`/`N` without pressing Enter; other keys are ignored. Non-terminal input falls back to line-based answers, and existing initializers keep requiring Enter. When `assumeYes` is `true`, permission prompts remain automatically approved

## [0.14.0] - 2026-11-07

### Added
- `SwiftPicker(interruptBehavior:assumeYes:)` treats every permission prompt as approved when `assumeYes` is `true`: `getPermission` returns `true` without asking, so `requiredPermission` and its `flagHint:` overload never throw. Text input, secret input, selection, and tree navigation still prompt. Pass a CLI's `--yes` flag here so it also applies to interactive runs, not only `NonInteractivePicker(assumeYes:)`

## [0.13.1] - 2026-10-31

No user-facing changes.

## [0.13.0] - 2026-10-31

### Added
- `SwiftPicker.getSecretInput(prompt:)` reads passwords and tokens without echoing typed characters, restores terminal echo after completion or interruption, and accepts piped input
- `getRequiredSecretInput(prompt:)` throws `SwiftPickerError.inputRequired` for empty input or `PickerInterruptedError` when a `SwiftPicker` secret prompt is interrupted; both secret input methods also have unlabeled prompt overloads
- `MockSwiftPicker(secretInputResult:)`, `capturedSecretPrompts`, and `ScriptedPicker.make(secretInputs:)` support configuring secret responses and capturing secret prompts independently of ordinary text input
- `NonInteractivePicker` returns an empty string for secret input without prompting, so required secret input throws `SwiftPickerError.inputRequired`

### Changed
- **BREAKING**: `CommandLineInput` now requires `getSecretInput(prompt:) -> String`; implement this method in custom conformers

## [0.12.1] - 2026-10-20

### Changed
- `SwiftPickerTesting` now re-exports `SwiftPickerKit`, so files that import `SwiftPickerTesting` can use public `SwiftPickerKit` APIs without a separate `import SwiftPickerKit`

## [0.12.0] - 2026-10-17

### Added
- `SwiftPicker(interruptBehavior:)` with `PickerInterruptBehavior.finishAsCancelled` (the default) and `.waitForTermination` to control interrupted selection prompts when the host keeps running. Use `.waitForTermination` only when the host always terminates on interrupt; otherwise the prompt never returns
- `PickerInterruptedError` distinguishes Ctrl+C or SIGTERM from user cancellation in `SwiftPicker`'s `requiredSingleSelection` and `requiredTreeNavigation`, including their `flagHint:` overloads, and `requiredMultiSelection(flagHint:)`. Catch this error to stop the interrupted workflow when the host keeps running

### Fixed
- Selection prompts restore the terminal before forwarding SIGINT or SIGTERM to the host's signal handling, and restore the host's original handlers when the prompt closes; hosts without a handler now terminate by the received signal instead of always exiting with code 130
- Interrupted single selection, multi-selection, and tree navigation stop processing input when the host keeps running; with the default interrupt behavior, optional selections return `nil` or an empty array

## [0.11.0] - 2026-09-14

### Added
- `ScriptedPicker.make(...)` and `ScriptedPicker.silent()` in `SwiftPickerTesting` for building `MockSwiftPicker` instances with independent ordered response queues for multi-prompt tests; exhausted queues fall back to empty input, denied permission, or no selection

## [0.10.0] - 2026-08-15

### Added
- `NonInteractivePicker`, a `CommandLinePicker` that never prompts — every method returns immediately with a "nothing was provided" value, so `required*` calls throw instead of hanging in scripted, piped, or CI runs. Pass `assumeYes: true` to resolve permission prompts to `true`
- `flagHint:` overloads of `getRequiredInput`, `requiredPermission`, `requiredSingleSelection`, `requiredMultiSelection`, and `requiredTreeNavigation` that name the command line flag a caller can pass instead of answering the prompt
- `requiredMultiSelection(prompt:items:flagHint:)`, which treats an empty selection as a failure rather than silently continuing with zero items
- `PickerRequirementError` with `missingInput`, `missingSelection`, and `confirmationRequired` cases, describing the missing value and the flag that supplies it
- `Sendable` conformance on `MockSingleSelectionOutcome`, `MockMultiSelectionOutcome`, and `MockTreeSelectionOutcome`
- The SwiftPickerKit API-reference skill now ships in this repo at `Skills/SwiftPickerKit/`, installable from the `nn-swift-skills` marketplace and pinned to this release's tag. It previously lived in a separate repo, where it drifted out of date
- A `Skill docs` CI check that fails pull requests changing the public API without updating `Skills/`, waivable with the `skip-skill-check` label

### Changed
- Adopted the Swift 6 language mode (`swift-tools-version: 6.2`). **Requires Xcode 26 or later to build.**
- Annotated the process-global signal handler state and `FileSystemNode.showHiddenFiles` / `selectionType` as `nonisolated(unsafe)`; call sites are unchanged

## [0.9.0] - 2025-12-11

### Added
- Directory browsing API (`browseDirectories`) with configurable file/folder selection via `FileSystemNode.SelectionType`
- Inline documentation for core tree navigation types and protocols

### Changed
- Removed `newScreen` parameter from `treeNavigation` methods (alternate screen buffer now always used)
- `MockSwiftPicker` is now `open` instead of `final` to allow subclassing in testing scenarios

## [0.8.1] - 2025-12-09

### Added
- Scroll support for second column in two-column tree navigation layouts

### Fixed
- Scrolling issue where long lists in tree navigation weren't being displayed properly

## [0.8.0] - 2025-12-08

### Added
- Child selection support in `MockSwiftPicker` for testing tree navigation with nested items
- `selectedChildIndex` parameter to `MockTreeSelectionOutcome` for granular test control
- New `.child(parentIndex:childIndex:)` factory method for configuring nested tree selections in tests

## [0.7.0] - 2025-12-04

### Added
- Dual-column tree navigation with parent item display when navigating into folders
- Additional convenience methods for `CommandLineSelection` protocol
- Comprehensive inline documentation for core types and protocols
- `showPromptText` parameter to tree navigation for controlling prompt visibility

### Changed
- **BREAKING**: Tree navigation now requires `TreeNavigationRoot<Item>` wrapper instead of `[Item]` array
- **BREAKING**: Removed `allowSelectingFolders` parameter from tree navigation API (use `TreeNodePickerItem.isSelectable` instead)
- **BREAKING**: Removed `startInsideFirstRoot` parameter from tree navigation API (root-start logic now handled internally)
- **BREAKING**: `showSelectedItemText` moved from default parameter to required protocol parameter
- Improved tree navigation rendering for left/right arrow indicators
- Enhanced empty folder identification to display metadata correctly

### Fixed
- Tree navigation bug when navigating parent node items
- Column navigation issues in two-column layouts
- Right arrow navigation incorrectly enabled for empty tree items
- Left/right arrow rendering in tree navigation headers

## [0.6.0] - 2025-11-20

### Added
- `showSelectedItemText` parameter to `CommandLineSelection` methods to control whether selected item text is displayed in the header

### Changed
- Moved required protocol methods to convenience extensions for `CommandLineInput`, `CommandLinePermission`, `CommandLineSelection`, and `CommandLineTreeNavigation` for cleaner protocol definitions

### Fixed
- Empty folder identification during tree navigation now correctly displays metadata
