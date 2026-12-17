# SwiftPickerKit

![Swift](https://img.shields.io/badge/Swift-5.9+-orange.svg)
![macOS](https://img.shields.io/badge/macOS-13.0+-blueviolet.svg)
![SPM](https://img.shields.io/badge/Swift%20Package%20Manager-compatible-brightgreen.svg)
![License](https://img.shields.io/badge/License-MIT-lightgrey.svg)

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Requirements](#requirements)
- [Installation](#installation)
- [Demo](#demo)
- [Usage](#usage)
  - [Basic Single Selection](#basic-single-selection)
  - [Multi-Selection](#multi-selection)
  - [Editing an Earlier Choice](#editing-an-earlier-choice)
  - [Empty and One-Item Lists](#empty-and-one-item-lists)
  - [Interrupt Handling](#interrupt-handling)
  - [Controlling Header Display](#controlling-header-display)
  - [Two-Column Layout with Static Detail](#two-column-layout-with-static-detail)
  - [Two-Column Layout with Dynamic Detail](#two-column-layout-with-dynamic-detail)
  - [Tree Navigation](#tree-navigation)
  - [Directory Browsing](#directory-browsing)
  - [Text Input & Permissions](#text-input--permissions)
  - [Custom Types](#custom-types)
  - [Colors & Themes](#colors--themes)
- [Architecture](#architecture)
- [Testing](#testing)
- [Dependencies](#dependencies)
- [Backstory](#backstory)
- [Acknowledgements](#acknowledgements)
- [Contributing](#contributing)
- [License](#license)

## Overview

SwiftPickerKit is a Swift Package Manager library for building interactive terminal-based pickers with support for single-selection, multi-selection, two-column layouts, and hierarchical tree navigation. The package provides a clean, protocol-oriented API for creating command-line interfaces with rich visual feedback and keyboard navigation.

## Features

- **Single & Multi-Selection** — Choose one or multiple items from lists with visual markers
- **Two-Column Layouts** — Display items with static or dynamic detail panels
- **Tree Navigation** — Browse hierarchical structures with breadcrumb paths and parent/child columns
- **Directory Browsing** — Navigate the file system with configurable file/folder selection filtering
- **Text Input & Permissions** — Prompt users for text input, hidden passwords or tokens, or yes/no confirmations with optional instant answers; automatically approve permission prompts with `assumeYes`
- **Customizable Layouts** — Configure single-column, static two-column, or dynamic two-column rendering
- **Colors & Themes** — Style whole items or individual text segments and customize picker colors
- **Scroll Support** — Automatic scrolling with visual indicators for large lists
- **Terminal Control** — Built on ANSITerminal for full terminal manipulation
- **Interrupt Handling** — Restore the terminal and preserve host signal handling, with configurable behavior for interrupted selection prompts
- **Testing Support** — Includes `SwiftPickerTesting` with `MockSwiftPicker` and `ScriptedPicker` for unit tests
- **State-Behavior-Renderer Architecture** — Clean separation between state management, input handling, and rendering

## Requirements

- macOS 13.0+
- Swift 5.9+
- Xcode 16.2+ (for development)

## Installation

### Swift Package Manager

Add the package to your `Package.swift`:
```swift
.package(url: "https://github.com/nikolainobadi/SwiftPickerKit", from: "0.17.0")
```

Then include it in your target dependencies:
```swift
.product(name: "SwiftPickerKit", package: "SwiftPickerKit")
```

Include this in your test target dependencies:
```swift
.product(name: "SwiftPickerTesting", package: "SwiftPickerKit")
```

## Demo

Want to see SwiftPickerKit in action before integrating it? Check out the [**SwiftPickerDemo**](SwiftPickerDemo/README.md) — a complete interactive demonstration of all features with detailed documentation and examples.

Run the demo from the package root:
```bash
cd SwiftPickerDemo
swift run SwiftPickerDemo <subcommand>
```

### Available Subcommands

- **`single`** — Single-selection picker
  - `-r, --required` — Require a selection (throws if none made)
  - `-s, --small` — Use a smaller non-scrolling list
  - `-d, --detail` — Show static detail column
  - `--empty` — List no items
  - `--one` — List exactly one item
  - `--single-item-mode confirm|list` — Ask yes/no for one item (default) or show the list

- **`multi`** — Multi-selection picker
  - `-s, --small` — Use a smaller non-scrolling list
  - `-d, --detail` — Show static detail column
  - `-p, --prechecked` — Start with some items checked. With `--one`, always show the list.
  - `--empty` — List no items
  - `--one` — List exactly one item
  - `--single-item-mode confirm|list` — Ask yes/no for one item (default) or show the list

- **`dynamic`** — Dynamic two-column detail picker
  - `-s, --small` — Use a smaller list
  - `-m, --multi` — Use multi-selection mode

- **`choose`** — Interactive menu to test all layouts and modes using SwiftPicker itself

- **`browse`** — Filesystem browser with tree navigation
  - `-p, --path <path>` — Starting path (defaults to home directory)
  - `-H, --show-hidden` — Show hidden files and folders

- **`secret`** — Text input without echoing typed characters
  - `-r, --required` — Require a secret (throws if none entered)

- **`colors`** — Styled items and custom themes
  - `-t, --theme` — Use a custom magenta theme
  - `--tree` — Show styled nodes in tree navigation

### Quick Start

Try the interactive chooser to explore all features:
```bash
cd SwiftPickerDemo
swift run SwiftPickerDemo choose
```

Or test a specific feature:
```bash
swift run SwiftPickerDemo single -d      # Single selection with detail column
swift run SwiftPickerDemo multi -s       # Multi selection with small list
swift run SwiftPickerDemo dynamic -m     # Dynamic detail with multi-select
swift run SwiftPickerDemo browse -p ~/Documents  # Browse filesystem starting at Documents
```

## Usage

### Basic Single Selection

```swift
import SwiftPickerKit

let picker = SwiftPicker()
let items = ["Option 1", "Option 2", "Option 3"]

if let selected = picker.singleSelection(
    prompt: "Choose an option",
    items: items,
    layout: .singleColumn
) {
    print("Selected: \(selected)")
}
```

### Multi-Selection

```swift
let picker = SwiftPicker()
let items = ["Feature A", "Feature B", "Feature C"]

let selected = picker.multiSelection(
    prompt: "Select features",
    items: items,
    layout: .singleColumn
)

print("Selected \(selected.count) items")
```

### Editing an Earlier Choice

Pass `initiallySelected:` to check items that match an earlier choice. Space toggles the highlighted item. Enter returns the checked items in list order, or `[]` if nothing is checked. Pressing `q` returns `nil`.

```swift
let picker = SwiftPicker()
let languages = ["Swift", "Kotlin", "Rust"]
let saved: Set = ["Swift", "Rust"]

if let edited = picker.multiSelection(
    prompt: "Which languages do you use?",
    items: languages,
    initiallySelected: { saved.contains($0) }
) {
    print("Saving \(edited)") // may be empty: everything was unchecked
} else {
    print("Cancelled: keeping the saved choice")
}
```

It also returns `nil` when the list is empty or the prompt is interrupted while the host keeps running. `NonInteractivePicker` always returns `nil` for this overload.

Custom `CommandLineSelection` conformers must implement `multiSelection(prompt:items:initiallySelected:layout:newScreen:showSelectedItemText:)`.

### Empty and One-Item Lists

When the list is empty, `SwiftPicker` skips the prompt. `singleSelection` and `multiSelection` with `initiallySelected:` return `nil`. The original `multiSelection` overload returns `[]`. Both `requiredSingleSelection` and `requiredMultiSelection` throw `PickerNoItemsError`, even when using a mock.

With exactly one item, `SwiftPicker` defaults to `.confirm` for single selection and the original `multiSelection` overload. It shows any two-column detail text and asks `Select "<item>"?`. Answering no returns `nil` for single selection or `[]` for multi-selection. With `assumeYes: true`, the picker selects the item without asking. The `initiallySelected:` overload always shows the one-row list, regardless of `singleItemMode` or `assumeYes`.

Pass `.showList` to display a one-row list instead.

```swift
let picker = SwiftPicker(interruptBehavior: .finishAsCancelled, assumeYes: false, permissionSubmitMode: .requireEnter, theme: .standard, singleItemMode: .showList)
```

### Interrupt Handling

When Ctrl+C (SIGINT) or SIGTERM interrupts a selection prompt, SwiftPicker restores the terminal and respects the host application's signal handling. With default system signal handling, the process terminates from the signal.

If the host keeps running, `SwiftPicker()` uses `.finishAsCancelled`. Single and tree selections and `multiSelection` with `initiallySelected:` return `nil`. The original `multiSelection` overload returns `[]`. On `SwiftPicker`, `requiredSingleSelection`, `requiredTreeNavigation`, and the `flagHint:` variants of required single, multi, and tree selection throw `PickerInterruptedError`. Pressing `q` still uses the usual cancellation behavior.

For hosts whose signal handling always terminates the process, use `.waitForTermination` to prevent an interrupted selection from returning while shutdown is underway. Only use this option when the host ends the process on every interrupt; otherwise, the prompt never returns.

```swift
import SwiftPickerKit

let picker = SwiftPicker(interruptBehavior: .waitForTermination)
```

### Controlling Header Display

The `showSelectedItemText` parameter controls whether the currently selected item's text is displayed in the picker header:

```swift
let picker = SwiftPicker()
let items = ["Option 1", "Option 2", "Option 3"]

// Show selected item text in header (default: true)
picker.singleSelection(
    prompt: "Choose an option",
    items: items,
    layout: .singleColumn,
    showSelectedItemText: true
)

// Hide selected item text from header
picker.singleSelection(
    prompt: "Choose an option",
    items: items,
    layout: .singleColumn,
    showSelectedItemText: false
)
```

This parameter is available for all selection methods: `singleSelection`, `multiSelection`, and `treeNavigation`.

### Two-Column Layout with Static Detail

```swift
let picker = SwiftPicker()
let items = ["Red", "Green", "Blue"]
let detailText = "Choose your favorite color.\nThis text remains static."

if let color = picker.singleSelection(
    prompt: "Pick a color",
    items: items,
    layout: .twoColumnStatic(detailText: detailText)
) {
    print("You chose: \(color)")
}
```

### Two-Column Layout with Dynamic Detail

```swift
struct Task: DisplayablePickerItem {
    let name: String
    let description: String

    var displayName: String { name }
}

let picker = SwiftPicker()
let tasks = [
    Task(name: "Review PR", description: "Check code quality and tests"),
    Task(name: "Write docs", description: "Update API documentation")
]

if let task = picker.singleSelection(
    prompt: "Select a task",
    items: tasks,
    layout: .twoColumnDynamic { $0.description }
) {
    print("Task: \(task.name)")
}
```

### Tree Navigation

```swift
import SwiftPickerKit

let picker = SwiftPicker()
let rootNode = FileSystemNode(url: URL(fileURLWithPath: "/Users/you/Projects"))
let root = TreeNavigationRoot(items: [rootNode])

if let selected = picker.treeNavigation(
    prompt: "Browse files",
    root: root
) {
    print("Selected: \(selected.url.path)")
}

// Conform to TreeNodePickerItem protocol for custom tree types
// Mark any TreeNodePickerItem with isSelectable = false to prevent selection (e.g., folders).
```

### Directory Browsing

Browse the file system with built-in support for file and folder selection filtering:

Use `.onlyFolders` to list and select only folders at every level, including the starting directory's contents. With `.onlyFiles`, folders remain visible for navigation, but only files can be selected.

```swift
import SwiftPickerKit
import Foundation

let picker = SwiftPicker()
let startPath = FileManager.default.homeDirectoryForCurrentUser

// Browse and select any file or folder (default behavior)
if let selected = picker.browseDirectories(
    prompt: "Select a file or folder",
    startURL: startPath
) {
    print("Selected: \(selected.url.path)")
}

// Only allow file selection
if let file = picker.browseDirectories(
    prompt: "Select a file",
    startURL: startPath,
    selectionType: .onlyFiles
) {
    print("Selected file: \(file.url.path)")
}

// Only show and allow selection of folders
if let folder = picker.browseDirectories(
    prompt: "Select a folder",
    startURL: startPath,
    selectionType: .onlyFolders
) {
    print("Selected folder: \(folder.url.path)")
}
```

### Text Input & Permissions

```swift
let picker = SwiftPicker()

// Get text input
let name = picker.getInput(prompt: "Enter your name:")

// Get required input (throws if empty)
let email = try picker.getRequiredInput(prompt: "Enter email:")

// Get secret input without echoing typed characters
let token = picker.getSecretInput(prompt: "Enter API token:")

// Get required secret input (throws if empty or interrupted)
let password = try picker.getRequiredSecretInput(prompt: "Enter password:")

// Get permission
if picker.getPermission(prompt: "Continue?") {
    print("User confirmed")
}
```

Secret prompts restore terminal echo after reading or interruption. Piped input is read as a normal line. With the default interrupt behavior, an interrupted secret prompt returns `""` if the host keeps running; `getRequiredSecretInput` throws `PickerInterruptedError`. Empty required secret input throws `SwiftPickerError.inputRequired`.

Custom `CommandLineInput` conformers must implement `getSecretInput(prompt:)`.

Permission prompts require Enter by default (`.requireEnter`). To accept `y`/`Y` or `n`/`N` immediately in a terminal, set `permissionSubmitMode` to `.immediate`. Other keys are ignored. When standard input is not a terminal, such as piped input, this mode falls back to requiring Enter.

```swift
let picker = SwiftPicker(interruptBehavior: .finishAsCancelled, assumeYes: false, permissionSubmitMode: .immediate)
if picker.getPermission(prompt: "Continue?") {
    print("User confirmed")
}
```

To honor a `--yes` flag in a terminal, pass it as `assumeYes`. Permission prompts then return `true` without asking; every other prompt still asks:

```swift
let assumeYes = true // Use the value of your parsed --yes flag.
let picker = SwiftPicker(interruptBehavior: .finishAsCancelled, assumeYes: assumeYes)
try picker.requiredPermission(prompt: "Delete all builds?") // never asks when assumeYes is true
```

When `assumeYes` is `true`, `permissionSubmitMode` has no effect because permission prompts are skipped.

### Custom Types

Conform your types to `DisplayablePickerItem`:

```swift
struct User: DisplayablePickerItem {
    let id: String
    let name: String
    let email: String  // Custom property, not required by protocol

    var displayName: String { name }
}

let users = [
    User(id: "1", name: "Alice", email: "alice@example.com"),
    User(id: "2", name: "Bob", email: "bob@example.com")
]

let picker = SwiftPicker()
if let user = picker.singleSelection(
    prompt: "Select user",
    items: users,
    layout: .singleColumn
) {
    print("Selected user: \(user.name) (\(user.email))")
}
```

For tree navigation, conform to `TreeNodePickerItem`:

```swift
struct Category: TreeNodePickerItem {
    let name: String
    let subcategories: [Category]
    let canSelect: Bool

    var displayName: String { name }
    var hasChildren: Bool { !subcategories.isEmpty }
    var isSelectable: Bool { canSelect }
    var metadata: TreeNodeMetadata? { nil }

    func loadChildren() -> [Category] {
        return subcategories
    }
}

let root = TreeNavigationRoot(items: [
    Category(name: "Electronics", subcategories: [
        Category(name: "Laptops", subcategories: [], canSelect: true),
        Category(name: "Phones", subcategories: [], canSelect: true)
    ], canSelect: false)
])

let picker = SwiftPicker()
if let category = picker.treeNavigation(
    prompt: "Select category",
    root: root
) {
    print("Selected: \(category.name)")
}
```

### Colors & Themes

Conform an item to `StyledPickerItem` to choose how its row is drawn:

```swift
struct Job: StyledPickerItem {
    let name: String
    let failed: Bool

    var displayName: String { name }
    var displayStyle: PickerTextStyle? { failed ? .failure : nil }
}
```

Inactive rows use the item's style; the active row keeps it and adds an underline. Items that return `nil`, or don't conform, use the theme's `inactiveText` color on inactive rows and the terminal's default foreground on the active row. `PickerTextStyle` combines a `PickerColor` (16 named colors or `.palette(UInt8)`) with bold, dim, and underline, and ships presets: `.success`, `.warning`, `.failure`, `.muted`, `.standout`, `.heading`. `TreeNode` takes a `displayStyle:` too.

To give parts of one row different styles, conform to `SegmentedPickerItem` and return `PickerTextSegment`s:

```swift
struct SkillRow: SegmentedPickerItem {
    let name: String
    let failedCases: Int

    var displayName: String { displaySegments.map(\.text).joined() }
    var displaySegments: [PickerTextSegment] {
        [
            PickerTextSegment(text: name.padding(toLength: 18, withPad: " ", startingAt: 0), style: nil),
            PickerTextSegment(text: failedCases > 0 ? "failed" : "passed", style: failedCases > 0 ? .failure : .success),
            PickerTextSegment(text: " · \(failedCases) failing", style: .muted)
        ]
    }
}
```

Segments with a `nil` style use the item's `displayStyle` (if it also conforms to `StyledPickerItem`); otherwise, they use the theme's `inactiveText` color on inactive rows and the terminal's default foreground on the active row. Long rows are cut across segments, and the active row underlines every segment.

Recolor the picker's own markers, pointers, arrows, and headers with a `PickerTheme`:

```swift
let picker = SwiftPicker(
    interruptBehavior: .finishAsCancelled,
    assumeYes: false,
    permissionSubmitMode: .requireEnter,
    theme: .standard  // or your own PickerTheme(...)
)
```

Colors are dropped automatically when output isn't a terminal, `NO_COLOR` is set to a non-empty value, or `TERM=dumb`; bold, dim, and underline stay so the active row remains visible.

## Architecture

SwiftPickerKit uses a **State-Behavior-Renderer** pattern:

- **State** (`BaseSelectionState`) — Tracks current selection, active index, options, and UI text
- **Behavior** (`SelectionBehavior`) — Handles arrow keys and special characters (enter/space/quit/backspace)
- **Renderer** (`ContentRenderer`) — Draws visible content to the terminal

The `SelectionHandler` orchestrates these three components in a render loop, managing signal handling, scrolling, header/footer rendering, and user input capture.

### Key Components

- **Core/** — `SwiftPicker` entry point, protocols, error types, signal handling
- **Picker/** — Public API extensions for each picker mode
- **Selection/** — Internal state/behavior/renderer implementations
- **Rendering/** — Shared rendering utilities (header, footer, scroll, text formatting)
- **Input/** — Default implementations wrapping ANSITerminal

## Testing

`SwiftPickerTesting` re-exports `SwiftPickerKit`, so importing it also makes SwiftPickerKit's public types and protocols available without a separate `import SwiftPickerKit`.

The package includes a `SwiftPickerTesting` module with `MockSwiftPicker` for testing without terminal I/O:

```swift
import Testing
import SwiftPickerTesting

@Test func testSelection() {
    let mock = MockSwiftPicker(
        selectionResult: .init(
            defaultSingle: .index(0),
            singleType: .ordered([.index(0)])
        )
    )

    let result = mock.singleSelection(
        prompt: "Test",
        items: ["Expected", "Other"],
        layout: .singleColumn
    )

    #expect(result == "Expected")
}
```

For flows that ask several kinds of questions, use `ScriptedPicker` to provide independent ordered response queues:

```swift
let picker = ScriptedPicker.make(permissions: [true], singles: [.index(1)], inputs: ["MyProject"], secretInputs: ["test-token"])

let name = picker.getInput(prompt: "Project name:")
let token = picker.getSecretInput(prompt: "API token:")
let confirmed = picker.getPermission(prompt: "Create?")
let selection = picker.singleSelection(prompt: "Choose a template", items: ["Library", "Executable"], layout: .singleColumn)
```

Each queue falls back safely when exhausted: text and secret input return `""`, permission prompts return `false`, single and tree selections return `nil`, and multi-selection returns an empty array. Use `ScriptedPicker.silent()` when every prompt should use these fallback values while still being captured for assertions.

Both `multiSelection` overloads share the `multis` queue. For a nonempty list passed with `initiallySelected:`, script `.cancelled` for `nil` or `.none` for a confirmed empty selection. `MockSwiftPicker.capturedInitialSelections` records the zero-based indices that started checked on each call to this overload.

`MockSwiftPicker` accepts `secretInputResult` independently of `inputResult` and records secret prompts in `capturedSecretPrompts`.

## Dependencies

- [ANSITerminalModified](https://github.com/nikolainobadi/ANSITerminalModified) (>= 0.6.0) — Terminal control and ANSI escape sequences

## Backstory
I think programming is one of the few fields where 'specialized laziness' is actually a superpower. While building custom command line tools may seem like a daunting task to some, I see it as a way to never have to waste time on the boring portions of my workflow ever again. But I'm an iOS developer. When I write code, I prefer to do it in Swift. Unfortunately, there aren't many Swift libraries for command line tools. And I feel like it's a catch-22 because nobody wants to write libraries for the command line using Swift because there aren't many libraries out there to help them, and there aren't many libraries out there because nobody wants to write them, and round and round we go.

`SwiftPickerKit` is simply my contribution to the (hopefully growing) ecosystem of Swift command line tools. It's easy to use, relatively lightweight, and best of all, it helps me write more command line tools to feed my 'specialized laziness'.

## Acknowledgements

This project was inspired by [How to Make an Interactive Picker for a Swift Command-Line Tool](https://www.polpiella.dev/how-to-make-an-interactive-picker-for-a-swift-command-line-tool/) by Pol Piella Abadia. Special thanks for the great tutorial.

## Contributing

Contributions are welcome! If you'd like to add a new feature, improve an existing feature, or fix a bug:

1. Fork the repository
2. Create your feature branch
3. Submit a PR with a clear description

Issues and suggestions are also welcome via [GitHub Issues](https://github.com/nikolainobadi/swiftpickerkit/issues/new)

## License

SwiftPickerKit is released under the MIT License. See [LICENSE](LICENSE) for details.
