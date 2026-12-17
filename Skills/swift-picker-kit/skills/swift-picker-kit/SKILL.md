---
name: swift-picker-kit
description: Swift API reference for SwiftPickerKit: terminal single- and multi-select pickers, column layouts, tree and directory browsing, plus text, secret, and yes/no prompts. Use when writing or testing interactive selection or input in a Swift command-line tool, even if SwiftPickerKit isn't named.
user-invocable: true
---

# SwiftPickerKit

Interactive terminal-based picker library for macOS with single-selection, multi-selection, two-column layouts, hierarchical tree navigation, and file system browsing.

**Dependency:** `https://github.com/nikolainobadi/SwiftPickerKit.git`
**Platforms:** macOS 13+ | **Swift tools:** 6.2 (Swift 6 language mode, requires Xcode 26+)

> This skill lives in the SwiftPickerKit repo under `Skills/swift-picker-kit/`. Any PR changing the
> package's public API must update it in the same change.

## Context Files

| File | Purpose | Load When |
|------|---------|-----------|
| `PickerApi.md` | Core picker protocols, SwiftPicker entry point, layouts, colors and themes, errors | Writing picker selection code, configuring layouts, styling items or themes, handling ordinary/secret input, permissions or interrupts |
| `TreeNavigationApi.md` | Tree navigation protocol, TreeNode, FileSystemNode, directory browsing | Implementing hierarchical navigation, file browsing, custom tree items |
| `TestingReference.md` | MockSwiftPicker, ScriptedPicker, and all mock result types | Writing tests for code that depends on CommandLinePicker |

## Quick Reference

### Production
- **Entry point:** `SwiftPicker()` — conforms to `CommandLinePicker` (typealias of all four protocols)
- **Interrupts:** `SwiftPicker()` uses `.finishAsCancelled`; choose `SwiftPicker(interruptBehavior: .waitForTermination)` only when the host ends the process on every interrupt. See `PickerApi.md` for signal handling and wrapper constraints.
- **`--yes` flag:** `SwiftPicker(interruptBehavior:assumeYes:)` — with `assumeYes: true`, permission prompts are approved silently, including the one-item confirmation in `.confirm` mode for selections without `initiallySelected:`. `NonInteractivePicker` never selects an item automatically. Pass the same flag to both pickers at the composition root.
- **Immediate permission answers:** `SwiftPicker(interruptBehavior: .finishAsCancelled, assumeYes: false, permissionSubmitMode: .immediate)` accepts `y`/`n` without Enter on a terminal; piped input still requires a line. Existing initializers use `.requireEnter`. See `PickerApi.md` for key and interrupt behavior.
- **Scripted/CI:** `NonInteractivePicker(assumeYes:)` — same protocols, never prompts; every primitive returns its "nothing provided" value so the `required*` variants throw instead of hanging
- **Depend on protocols:** Use `CommandLinePicker`, `CommandLineSelection`, `CommandLineInput`, `CommandLinePermission`, or `CommandLineTreeNavigation` as dependency types
- **Secret input:** `getSecretInput(prompt:)` hides terminal echo; `getRequiredSecretInput(prompt:)` rejects empty input. Custom `CommandLineInput` conformers must implement the secret primitive. See `PickerApi.md` for retries and interrupts.
- **Layouts:** `.singleColumn`, `.twoColumnStatic(detailText:)`, `.twoColumnDynamic(detailForItem:)`
- **Editing an earlier choice:** `multiSelection(prompt:items:initiallySelected:)` starts with matching items checked. Keep the saved choice on `nil` (no confirmation, including empty `items` or `NonInteractivePicker`) and save `[]` when the user confirms an empty selection. `SwiftPicker` shows the list even for one item. Custom `CommandLineSelection` conformers must implement the overload. See `PickerApi.md`.
- **Custom items:** Conform to `DisplayablePickerItem` (just `displayName: String`)
- **Colors:** Conform items to `StyledPickerItem` (`displayStyle: PickerTextStyle?`) to color rows, or to `SegmentedPickerItem` (`displaySegments: [PickerTextSegment]`) for several styles in one row; pass a `PickerTheme` to `SwiftPicker(interruptBehavior:assumeYes:permissionSubmitMode:theme:)` to recolor the chrome. `NO_COLOR`/`TERM=dumb` drop colors but keep underline. See `PickerApi.md`.
- **Tree items:** Conform to `TreeNodePickerItem` for hierarchical navigation; use `FileSystemNode` for filesystem browsing
- **Empty and one-item lists:** Empty lists draw nothing — optional selections return `nil`/`[]`, required ones throw `PickerNoItemsError` (all conformers). For selections without `initiallySelected:`, the default `.confirm` mode asks `Select "<item>"?` when there is one item. Pass `singleItemMode: .showList` to `SwiftPicker(interruptBehavior:assumeYes:permissionSubmitMode:theme:singleItemMode:)` to show the list. See `PickerApi.md`.
- **Named flags:** `flagHint:` overloads of the `required*` methods report which CLI flag supplies a value instead of prompting for it
- **Errors:** `SwiftPickerError.selectionCancelled` (user quit), `.inputRequired` (empty text input); `PickerRequirementError` from the `flagHint:` overloads; `PickerNoItemsError` from required selections given an empty list; `PickerInterruptedError` for interrupted required selections or secret input on `SwiftPicker` when the host keeps running and the picker uses `.finishAsCancelled`

### Testing
- **Import:** `import SwiftPickerTesting` also exposes the public `SwiftPickerKit` API; a separate `import SwiftPickerKit` is unnecessary for public picker types.
- **`MockSwiftPicker`** — Open class conforming to `CommandLinePicker`; no terminal I/O
- **`ScriptedPicker.make(...)`** — Builds a `MockSwiftPicker` from independent ordered queues for multi-prompt flows
- **Secret responses:** `MockSwiftPicker(secretInputResult:)` or `ScriptedPicker.make(secretInputs:)` supplies a separate queue from ordinary input.
- **`ScriptedPicker.silent()`** — Uses empty queues and fallback responses while still capturing prompts
- **Testing selection edits:** For a nonempty list, script `.cancelled` to return `nil` from `initiallySelected:`. Script `.none` to confirm an empty selection. A drained `multis:` queue also confirms an empty selection.
- **Response modes:** `.ordered([...])` for sequential responses, `.dictionary([prompt: value])` for prompt-keyed
- **Prompt capture:** `capturedPrompts`, `capturedSecretPrompts`, `capturedSingleSelectionPrompts`, `capturedMultiSelectionPrompts`, `capturedInitialSelections`, `capturedTreeNavigationPrompts`

## Examples

- "Add a single-selection picker to this CLI command" -> Loads `PickerApi.md`
- "Let the user browse directories and select a file" -> Loads `TreeNavigationApi.md`
- "Write tests for the feature that uses SwiftPicker" -> Loads `TestingReference.md`
