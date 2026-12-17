# Picker API

Core protocols, entry point, layout options, and error types for SwiftPickerKit's interactive terminal pickers.

---

## Protocol: DisplayablePickerItem

All items displayed in pickers must conform to this protocol.

```swift
public protocol DisplayablePickerItem {
    var displayName: String { get }
}
```

### Properties

| Property | Type | Description |
|----------|------|-------------|
| `displayName` | `String` | Text displayed for this item in the picker |

### Usage Example

```swift
struct MenuItem: DisplayablePickerItem {
    let displayName: String
    let action: () -> Void
}
```

> **Note:** `String` has a built-in conformance (`displayName` returns `self`), so `[String]` arrays work directly with all picker methods.

---

## Protocol: StyledPickerItem

Opt-in protocol for items that choose how their row is drawn. Items that don't conform keep the theme's default look.

```swift
public protocol StyledPickerItem: DisplayablePickerItem {
    var displayStyle: PickerTextStyle? { get }
}
```

| Property | Type | Description |
|----------|------|-------------|
| `displayStyle` | `PickerTextStyle?` | The row's style; `nil` uses the theme's `inactiveText` color |

### Row Styling Rules

- **Inactive rows** use `displayStyle`, or `theme.inactiveText` when it is `nil`
- **The active list row** keeps `displayStyle` (or the default foreground) and adds an underline
- **Tree navigation**: the focused active row adds an underline while retaining `displayStyle` or `theme.inactiveText`; rows in the unfocused column are also dimmed; an empty-folder hint row uses `theme.emptyHint`
- The plain `displayName` is truncated **before** styling — never embed escape codes in `displayName`
- `TreeNode` conforms through its `displayStyle` property (see `TreeNavigationApi.md`)

### Usage Example

```swift
struct Job: StyledPickerItem {
    let name: String
    let failed: Bool

    var displayName: String { name }
    var displayStyle: PickerTextStyle? { failed ? .failure : nil }
}
```

---

## Protocol: SegmentedPickerItem

Opt-in protocol for items whose row is drawn in several styles (for example a red `failed` and a yellow `not fixed` in one row). Pickers draw `displaySegments` in place of `displayName`; `displayName` is still used for the header's `Selected:` line and the tree breadcrumb, so derive it from the segments.

```swift
public protocol SegmentedPickerItem: DisplayablePickerItem {
    var displaySegments: [PickerTextSegment] { get }
}

public struct PickerTextSegment: Sendable, Equatable {
    public let text: String
    public let style: PickerTextStyle?
    public init(text: String, style: PickerTextStyle?)
}
```

### Segment Rules

- A segment with a `nil` style uses the item's `displayStyle` (when it also conforms to `StyledPickerItem`), otherwise `theme.inactiveText`
- **The active list row** underlines every segment; segments without a segment or item style use the default foreground instead of `theme.inactiveText`
- **Truncation** cuts across segments by combined width; the cut segment ends with `…` in its own style
- **Tree navigation**: the icon is drawn before the segments; the focused active row underlines every segment and keeps the `theme.inactiveText` fallback; every segment is dimmed in the unfocused column, and an empty-folder hint row uses `theme.emptyHint` for all of them
- Segment text must be plain — never embed escape codes
- Width counts each Swift `Character` as one column, so wide characters such as emoji can still overflow; account for this when choosing segment text and padding

### Usage Example

```swift
struct SkillRow: SegmentedPickerItem {
    let name: String
    let failed: Bool

    var displayName: String { displaySegments.map(\.text).joined() }
    var displaySegments: [PickerTextSegment] {
        [
            PickerTextSegment(text: name.padding(toLength: 18, withPad: " ", startingAt: 0), style: nil),
            PickerTextSegment(text: failed ? "failed" : "passed", style: failed ? .failure : .success),
            PickerTextSegment(text: " · not fixed", style: .warning)
        ]
    }
}
```

---

## Struct: PickerTextStyle

```swift
public struct PickerTextStyle: Sendable, Equatable {
    public let color: PickerColor?
    public let isBold: Bool
    public let isDim: Bool
    public let isUnderlined: Bool

    public init(color: PickerColor?, isBold: Bool, isDim: Bool, isUnderlined: Bool)
}
```

| Preset | Look |
|--------|------|
| `.heading` | bold, default color |
| `.muted` | dim |
| `.standout` | bold magenta |
| `.success` | bold green |
| `.warning` | bold yellow |
| `.failure` | bold red |

Add custom presets in a `PickerTextStyle` extension.

---

## Enum: PickerColor

The 16 named ANSI colors (`.black` … `.white`, `.brightBlack` … `.brightWhite`) plus `.palette(UInt8)` for xterm 256-color values. Named colors take their shade from the user's terminal palette.

---

## Struct: PickerTheme

Colors for the picker's own chrome. Every property is `PickerColor?` (`nil` = terminal default), and the memberwise `init` requires all of them.

| Property | Colors | `.standard` |
|----------|--------|-------------|
| `marker` | Filled `●` marker | `.brightGreen` |
| `inactiveText` | Hollow `○` marker and unstyled inactive rows | `.palette(250)` |
| `detailText` | Right-hand detail column text | `.palette(250)` |
| `divider` | `│` column separator | `.palette(240)` |
| `activePointer` | `➤` in the focused tree column | `.brightGreen` |
| `inactivePointer` | `•` in the unfocused tree column | `.palette(244)` |
| `emptyHint` | Empty-folder row hint and header message | `.palette(208)` |
| `columnHeader` | Tree column titles | `.palette(102)` |
| `breadcrumb` | Tree breadcrumb path | `.brightBlue` |
| `selectedHeader` | `Selected:` header line | `.palette(51)` |
| `scrollArrow` | Scroll arrows and `←`/`→` column hints | `.brightGreen` |
| `placeholder` | `(empty folder)` / `Root level` placeholders | `.palette(240)` |
| `subtitle` | `TreeNodeMetadata.subtitle` in the header | `.palette(240)` |
| `metadataDetail` | `TreeNodeMetadata.detailLines` in the header | `.palette(244)` |

Pass a theme through `SwiftPicker(interruptBehavior:assumeYes:permissionSubmitMode:theme:)`.

### Color Support

Colors are dropped when standard output isn't a terminal, `NO_COLOR` is set to a non-empty value, or `TERM` is `dumb`. Bold, dim, and underline are still drawn so the active row stays visible. There is no override to force color on.

---

## Protocol: CommandLineInput

Text input from the terminal.

```swift
public protocol CommandLineInput {
    func getInput(prompt: String) -> String
    func getSecretInput(prompt: String) -> String
}
```

### Methods

| Method | Returns | Description |
|--------|---------|-------------|
| `getInput(prompt:)` | `String` | Reads a line of text input; returns empty string if user enters nothing |
| `getInput(_:)` | `String` | Convenience overload with unlabeled prompt |
| `getRequiredInput(prompt:) throws` | `String` | Throws `SwiftPickerError.inputRequired` if input is empty |
| `getRequiredInput(_:) throws` | `String` | Convenience overload with unlabeled prompt |
| `getRequiredInput(prompt:flagHint:) throws` | `String` | Throws `PickerRequirementError.missingInput` naming the CLI flag that supplies the value |
| `getSecretInput(prompt:)` | `String` | Reads input without terminal echo; returns empty string when no input is provided or the read is interrupted |
| `getSecretInput(_:)` | `String` | Convenience overload with unlabeled prompt |
| `getRequiredSecretInput(prompt:) throws` | `String` | Throws `SwiftPickerError.inputRequired` if empty, or `PickerInterruptedError` for an interrupted `SwiftPicker` read |
| `getRequiredSecretInput(_:) throws` | `String` | Convenience overload with unlabeled prompt |

### Input Behavior

Both required input variants check `input.isEmpty` — whitespace-only strings pass validation.
`SwiftPicker` uses standard line input without an alternate screen. Empty ordinary or secret input
can offer up to two retries through a yes/no prompt; an interrupted secret read finishes without
asking to retry.

Use secret input for passwords and tokens. On a terminal, `SwiftPicker` disables echo while
reading and restores the saved settings afterward, including before forwarding SIGINT or SIGTERM
to the host. Piped input is read as is. Unlike `NonInteractivePicker`, a live `SwiftPicker` still
reads standard input in piped or CI contexts.

With `.finishAsCancelled`, an interrupted secret read returns `""` when the host keeps running;
its required variant throws `PickerInterruptedError`. With `.waitForTermination`, it waits for
the host to end the process after restoring echo. Interruption detection requires a `SwiftPicker`
receiver, including one held through `CommandLineInput`; a custom wrapper receives the usual
empty-input error instead.

Custom `CommandLineInput` conformers must implement `getSecretInput(prompt:)`; there is no default
implementation. Secret input has labeled and unlabeled required forms, but no `flagHint:` overload.

### Usage Example

```swift
func configure(picker: some CommandLineInput) throws {
    let name = try picker.getRequiredInput(prompt: "Project name: ")
    let description = picker.getInput(prompt: "Description (optional): ")
    let token = try picker.getRequiredSecretInput(prompt: "API token: ")
}
```

---

## Protocol: CommandLinePermission

Yes/no confirmation from the terminal.

```swift
public protocol CommandLinePermission {
    func getPermission(prompt: String) -> Bool
}
```

### Methods

| Method | Returns | Description |
|--------|---------|-------------|
| `getPermission(prompt:)` | `Bool` | Returns true for yes, false for no |
| `getPermission(_:)` | `Bool` | Convenience overload with unlabeled prompt |
| `requiredPermission(prompt:) throws` | `Void` | Throws `SwiftPickerError.selectionCancelled` when permission denied |
| `requiredPermission(_:) throws` | `Void` | Convenience overload with unlabeled prompt |
| `requiredPermission(prompt:flagHint:) throws` | `Void` | Throws `PickerRequirementError.confirmationRequired` naming the CLI flag that grants consent |

### Permission Submission

`SwiftPicker()` requires Enter after an answer. To accept a terminal keypress immediately,
configure the concrete picker at the composition root:

```swift
import SwiftPickerKit

let picker = SwiftPicker(interruptBehavior: .finishAsCancelled, assumeYes: false, permissionSubmitMode: .immediate)
let confirmed = picker.getPermission(prompt: "Continue?")
```

The protocol methods stay the same. See `PermissionSubmitMode` below for accepted keys,
piped-input fallback, and interruption behavior.

### Usage Example

```swift
func dangerousAction(picker: some CommandLinePermission) throws {
    try picker.requiredPermission(prompt: "Delete all data? (y/n): ")
    // Only reached if user confirmed
}
```

---

## Protocol: CommandLineSelection

Single and multi-selection pickers with layout support.

```swift
public protocol CommandLineSelection {
    func singleSelection<Item: DisplayablePickerItem>(
        prompt: String, items: [Item], layout: PickerLayout<Item>,
        newScreen: Bool, showSelectedItemText: Bool
    ) -> Item?

    func multiSelection<Item: DisplayablePickerItem>(
        prompt: String, items: [Item], layout: PickerLayout<Item>,
        newScreen: Bool, showSelectedItemText: Bool
    ) -> [Item]

    func multiSelection<Item: DisplayablePickerItem>(
        prompt: String, items: [Item], initiallySelected: (Item) -> Bool,
        layout: PickerLayout<Item>, newScreen: Bool, showSelectedItemText: Bool
    ) -> [Item]?
}
```

### Methods

| Method | Returns | Description |
|--------|---------|-------------|
| `singleSelection(prompt:items:layout:newScreen:showSelectedItemText:)` | `Item?` | User picks one item; `nil` if cancelled (quit key) |
| `singleSelection(_:items:layout:newScreen:showSelectedItemText:)` | `Item?` | Convenience with unlabeled prompt |
| `requiredSingleSelection(prompt:items:layout:newScreen:showSelectedItemText:) throws` | `Item` | Throws `.selectionCancelled` if user quits; `PickerNoItemsError` if `items` is empty |
| `requiredSingleSelection(_:items:layout:newScreen:showSelectedItemText:) throws` | `Item` | Convenience with unlabeled prompt |
| `multiSelection(prompt:items:layout:newScreen:showSelectedItemText:)` | `[Item]` | User toggles items with space, confirms with enter; empty array if cancelled |
| `multiSelection(_:items:layout:newScreen:showSelectedItemText:)` | `[Item]` | Convenience with unlabeled prompt |
| `multiSelection(prompt:items:initiallySelected:layout:newScreen:showSelectedItemText:)` | `[Item]?` | Starts with some items checked; `nil` if cancelled, `[]` if confirmed with nothing checked |
| `multiSelection(prompt:items:initiallySelected:layout:newScreen:)` | `[Item]?` | Defaults `layout` and `newScreen` and passes `showSelectedItemText: true` |
| `multiSelection(_:items:initiallySelected:layout:newScreen:showSelectedItemText:)` | `[Item]?` | Convenience with unlabeled prompt |
| `requiredSingleSelection(prompt:items:flagHint:layout:newScreen:showSelectedItemText:) throws` | `Item` | Throws `PickerRequirementError.missingSelection` naming the CLI flag that supplies the choice; `PickerNoItemsError` if `items` is empty |
| `requiredMultiSelection(prompt:items:flagHint:layout:newScreen:showSelectedItemText:) throws` | `[Item]` | Throws `PickerRequirementError.missingSelection` when the result is empty; `PickerNoItemsError` if `items` is empty |

For `SwiftPicker` using `.finishAsCancelled`, required selection methods also throw
`PickerInterruptedError` when SIGINT or SIGTERM ends the prompt and the host keeps running.
This includes both `requiredSingleSelection` forms and the `flagHint:` single/multi variants.

### Editing an Earlier Choice

Use the `initiallySelected:` overload when the user is changing a saved multi-selection. The
closure runs on each item and returns `true` for those that should start checked.
In this example, `languages` is the list of available strings, `saved` holds the previous choices,
and `save(_:)` persists the confirmed result.

```swift
guard let edited = picker.multiSelection(
    prompt: "Which languages do you use?",
    items: languages,
    initiallySelected: { saved.contains($0) }
) else {
    return // Keep the saved choice when there is no confirmation.
}

save(edited) // Save even when the user confirms an empty selection.
```

| What happens | Result |
|--------------|--------|
| Enter | The checked items, in list order |
| Enter with nothing checked | `[]` |
| `q`, or SIGINT/SIGTERM with `.finishAsCancelled` when the host keeps running | `nil` |
| `items` is empty | `nil`, nothing drawn |
| `NonInteractivePicker` | `nil` |

- `SwiftPicker` supports all three layouts and shows the list even for one item. This lets the user uncheck that item and confirm with Enter, or quit with `q`, regardless of `singleItemMode` and `assumeYes`.
- Handle the optional result at the call site. The `requiredMultiSelection` overload uses the form without `initiallySelected:` and throws for an empty result.
- Custom `CommandLineSelection` conformers must implement the full `initiallySelected:` signature, including `showSelectedItemText:`.

### Empty and One-Item Lists

This table covers the selections without `initiallySelected:`; see above for that overload.

| Items | `singleSelection` | `requiredSingleSelection` | `multiSelection` |
|-------|-------------------|---------------------------|------------------|
| 0 | `nil`, nothing drawn | throws `PickerNoItemsError` | `[]`, nothing drawn |
| 1, `.confirm` (default) | yes/no prompt: yes → item, no → `nil` | no → throws `.selectionCancelled` (or `PickerInterruptedError`) | yes → `[item]`, no → `[]` |
| 1, `.showList` | the picker list | the picker list | the picker list |
| 2+ | the picker list | the picker list | the picker list |

- `SingleItemSelectionMode` is set on `SwiftPicker` only (see `init(...singleItemMode:)` below).
  `MockSwiftPicker`, `ScriptedPicker`, and `NonInteractivePicker` never ask the yes/no question;
  they answer one-item lists like longer ones.
- The empty-list check for the `required*` methods lives in the protocol extensions, so every
  conformer throws `PickerNoItemsError`, mocks included. `PickerNoItemsError` is checked before
  any prompt, so the `flagHint:` variants report it instead of "pass --flag".
- The yes/no prompt is the caller's prompt without a trailing `:`, then the layout's detail text
  (`twoColumnStatic`'s text or `twoColumnDynamic`'s text for the item), then `Select "<displayName>"?`.
- It is a permission prompt: `assumeYes: true` selects the only item without asking, and
  `PermissionSubmitMode` decides whether the answer needs Enter. An interrupted `.immediate` answer
  makes required selections throw `PickerInterruptedError`. An explicit no throws
  `SwiftPickerError.selectionCancelled` for ordinary required single selection or
  `PickerRequirementError.missingSelection` for either required selection with `flagHint:`.
- Confirmation skips the list screen, so `newScreen` and `showSelectedItemText` have no effect.
  The picker still evaluates `detailForItem` to build the question even with `assumeYes: true`.

### Default Parameter Values

- `layout: .singleColumn`
- `newScreen: true`
- `showSelectedItemText: true`

> **Careful:** these defaults are **not** applied uniformly. The labeled
> `requiredSingleSelection(prompt:items:layout:newScreen:showSelectedItemText:)` declares **no**
> default values, so `requiredSingleSelection(prompt:items:)` does not compile. Only the unlabeled
> `requiredSingleSelection(_:items:)` and the `flagHint:` overload carry defaults. The non-throwing
> `singleSelection` / `multiSelection` carry them in both labeled and unlabeled forms. With
> `initiallySelected:`, the labeled form defaults only `layout` and `newScreen`; to pass
> `showSelectedItemText`, use the unlabeled form or supply every argument.

### Empty Multi-Selection Is Ambiguous

Without `initiallySelected:`, `multiSelection` returns `[]` when the user confirms an empty selection,
cancels, or gets no prompt. Use `requiredMultiSelection(prompt:items:flagHint:)` when an empty result
should be an error. Use `initiallySelected:` when the caller needs to distinguish a confirmed empty
selection (`[]`) from no confirmation (`nil`).

### Selection Behavior

**Single mode:** Arrow keys navigate, enter selects the highlighted item, space does nothing, quit returns `nil`.

**Multi mode:** Arrow keys navigate, Space toggles the highlighted item, and Enter confirms all checked items, including any items that started checked and are still checked. Press `q` to discard changes and return `[]` (`nil` with `initiallySelected:`).

**Screen handling:** For list selections, `SwiftPicker` with `newScreen: true` enters the terminal's alternative screen buffer (preserves original terminal content). When `false`, it draws directly in the current buffer. On exit, `exitAlternativeScreen()` and `enableNormalInput()` are always called regardless of `newScreen` value.

### Usage Example

```swift
let picker = SwiftPicker()
let colors = ["Red", "Green", "Blue"]

// Single selection
guard let chosen = picker.singleSelection(prompt: "Pick a color:", items: colors) else {
    print("Cancelled")
    return
}

// Multi selection with two-column layout
let selected = picker.multiSelection(
    prompt: "Select colors:",
    items: colors,
    layout: .twoColumnStatic(detailText: "Choose one or more colors from the list.")
)
```

---

## Enum: PickerLayout

Controls the visual layout of selection pickers.

```swift
public enum PickerLayout<Item: DisplayablePickerItem> {
    case singleColumn
    case twoColumnStatic(detailText: String)
    case twoColumnDynamic(detailForItem: (Item) -> String)
}
```

### Cases

| Case | Associated Values | Description |
|------|-------------------|-------------|
| `singleColumn` | None | Vertical list of items |
| `twoColumnStatic` | `detailText: String` | Left column items, right column shows fixed text |
| `twoColumnDynamic` | `detailForItem: (Item) -> String` | Left column items, right column updates per highlighted item |

### Layout Rendering Details

- **Column widths:** Left = `max(18, screenWidth / 3)`, right = remaining space minus 3
- **Dynamic detail:** The closure is called on every render frame with the currently highlighted item
- **Static text:** Word-wrapped once per render to fit the right column width

### Usage Example

```swift
struct Feature: DisplayablePickerItem {
    let displayName: String
    let detail: String
}

let features: [Feature] = [...]
let layout: PickerLayout<Feature> = .twoColumnDynamic { item in item.detail }
let selected = picker.singleSelection(prompt: "Select feature:", items: features, layout: layout)
```

---

## Enum: PickerDividerStyle

Divider line styles used in picker rendering.

```swift
public enum PickerDividerStyle {
    case single    // ────────
    case double    // ========
    case dashed    // - - - -
    case none      // (empty)
    case custom(String)
}
```

### Cases

| Case | Associated Values | Description |
|------|-------------------|-------------|
| `single` | None | Repeating `─` character |
| `double` | None | Repeating `=` character |
| `dashed` | None | Repeating `- ` pattern |
| `none` | None | Empty string (no divider) |
| `custom` | `String` | Repeating the provided token |

---

## Enum: SwiftPickerError

Errors thrown by required/throwing variants of picker methods.

```swift
public enum SwiftPickerError: Error {
    case inputRequired
    case selectionCancelled
}
```

### Cases

| Case | Associated Values | Description |
|------|-------------------|-------------|
| `inputRequired` | None | Thrown by `getRequiredInput` or `getRequiredSecretInput` when input string is empty |
| `selectionCancelled` | None | Thrown by `requiredSingleSelection`, `requiredPermission`, `requiredTreeNavigation` when user quits |

> `SwiftPickerError` is a public non-frozen enum in a package without library evolution, so
> downstream exhaustive `switch`es compile without `@unknown default`. Adding a case is
> source-breaking — that is why the `flagHint:` overloads throw a separate type.

---

## Enum: PickerRequirementError

Thrown by the `flagHint:` variants of the `required*` methods.

```swift
public enum PickerRequirementError: Error, LocalizedError {
    case missingInput(prompt: String, flagHint: String?)
    case missingSelection(prompt: String, flagHint: String?)
    case confirmationRequired(prompt: String, flagHint: String?)
}
```

### Cases

| Case | Thrown by | Rendered message |
|------|-----------|------------------|
| `missingInput` | `getRequiredInput(prompt:flagHint:)` | `Missing required value for "Project name". Pass --name.` |
| `missingSelection` | `requiredSingleSelection` / `requiredMultiSelection` / `requiredTreeNavigation` with `flagHint:` | `No selection made for "Choose a target". Pass --target.` |
| `confirmationRequired` | `requiredPermission(prompt:flagHint:)` | `Confirmation required for "Delete all builds?". Pass --force.` |

When `flagHint` is `nil` the message ends `Provide it as an argument.`, except
`confirmationRequired`, which falls back to `Pass --yes.`

### Mode Neutrality

These overloads fire for a live `SwiftPicker` too — pressing Enter at an empty prompt throws
`missingInput` just as a scripted run does. The messages deliberately never mention interactive or
non-interactive mode so they read correctly in both cases.

### Error Types On One Call Path

Adopting `flagHint:` incrementally leaves some calls throwing `SwiftPickerError` and others
`PickerRequirementError`. Interrupted required selections or secret input on `SwiftPicker` can also throw
`PickerInterruptedError`; handle that separately when the workflow should stop. Catch the remaining
errors by type, or catch `Error` and render `localizedDescription` —
`PickerRequirementError` conforms to `LocalizedError` so it prints its message; `SwiftPickerError`
does not, so it prints its case name.

---

## Struct: PickerNoItemsError

Thrown when a required selection is given an empty list, so there is nothing to choose.

```swift
public struct PickerNoItemsError: Error, Equatable, LocalizedError {
    public let prompt: String
    public init(prompt: String)
    public var errorDescription: String? { get }
}
```

The localized message is `No options available for "<prompt>".`. It is thrown, without prompting,
by both `requiredSingleSelection` forms and the `flagHint:` variants of `requiredSingleSelection`
and `requiredMultiSelection`, on every conformer. The optional `singleSelection` and
`multiSelection` return `nil` or `[]` for an empty list instead. A separate type, like
`PickerInterruptedError`, so `SwiftPickerError` gains no case that would break exhaustive `switch`es.

---

## Struct: PickerInterruptedError

A separate error for a required selection or secret input ended by SIGINT (Ctrl+C) or SIGTERM while the host
keeps running and the picker uses `.finishAsCancelled`.

```swift
public struct PickerInterruptedError: Error, Equatable, LocalizedError {
    public init()
    public var errorDescription: String? { get }
}
```

The localized message is `"The prompt was interrupted."`. It is thrown by
`requiredSingleSelection` and `requiredTreeNavigation`, including their `flagHint:` overloads,
and by `requiredMultiSelection(prompt:items:flagHint:)` and both `getRequiredSecretInput` forms.
Ordinary text input and permission methods do not use this interruption error. Pressing the quit key still produces the usual cancellation
or missing-selection error.

Detection requires the receiver to be a `SwiftPicker`, including one held through a picker
protocol. A custom conformer that wraps a `SwiftPicker` gets its usual cancellation or
empty-input error from these protocol extensions instead. `MockSwiftPicker` and `NonInteractivePicker` do not report
interruptions. Non-throwing selections still return `nil` or `[]`; interrupted secret input returns `""`.

---

## Struct: NonInteractivePicker

A `CommandLinePicker` that never prompts, for scripted, piped, or CI contexts.

```swift
public struct NonInteractivePicker: CommandLinePicker, Sendable {
    public init(assumeYes: Bool = false)
}
```

### Behavior

| Call | Result |
|------|--------|
| `getInput(prompt:)` | `""` |
| `getSecretInput(prompt:)` | `""` |
| `getRequiredSecretInput(prompt:)` | throws `SwiftPickerError.inputRequired` |
| `getRequiredInput(prompt:)` | throws `SwiftPickerError.inputRequired` |
| `getPermission(prompt:)` | `assumeYes` |
| `requiredPermission(prompt:)` | throws `SwiftPickerError.selectionCancelled` unless `assumeYes` |
| `singleSelection(...)` | `nil` |
| `requiredSingleSelection(...)` without a flag hint | throws `PickerNoItemsError` for an empty list or `SwiftPickerError.selectionCancelled` for a nonempty list |
| `requiredSingleSelection` / `requiredMultiSelection` with `flagHint:` | throws `PickerNoItemsError` for an empty list or `PickerRequirementError.missingSelection` for a nonempty list |
| `multiSelection(...)` | `[]` |
| `multiSelection(...)` with `initiallySelected:` | `nil` |
| `treeNavigation(...)` | `nil` |
| `browseDirectories(...)` | `nil` |

Required selections check for empty lists before calling the selection primitives. Even with
`assumeYes: true`, `NonInteractivePicker` returns `nil` or `[]` for a one-item list.

### Guarantees

Never blocks and never waits on a human — no terminal I/O, no signal handlers, no alternate screen
buffer. Every method returns immediately, and the type is `Sendable`.

### browseDirectories Caveat

`browseDirectories` always returns `nil`, but reaching it through `any CommandLinePicker` or a
generic `some CommandLinePicker` **with the trailing arguments omitted** binds to the convenience
overload in `CommandLineTreeNavigation`, not to the struct's own member. That overload reads one
directory listing from disk and assigns `FileSystemNode.selectionType` before delegating. Only the
return value is unaffected.

This cannot be prevented from outside `CommandLineTreeNavigation`: default arguments on a protocol
extension member bind statically, and the protocol requirement declares none. Pass every argument
explicitly, or hold a concrete `NonInteractivePicker`, to avoid it.

### Usage Example

```swift
let picker: any CommandLinePicker = isInteractive
    ? SwiftPicker(interruptBehavior: .finishAsCancelled, assumeYes: assumeYes)
    : NonInteractivePicker(assumeYes: assumeYes)

let name = try picker.getRequiredInput(prompt: "Project name", flagHint: "--name")
```

---

## Typealias: CommandLinePicker

Combines all four interaction protocols into a single dependency type.

```swift
public typealias CommandLinePicker = CommandLineInput & CommandLinePermission & CommandLineSelection & CommandLineTreeNavigation
```

### Usage Example

```swift
class AppCoordinator {
    let picker: CommandLinePicker

    init(picker: CommandLinePicker) {
        self.picker = picker
    }
}

// Production
let coordinator = AppCoordinator(picker: SwiftPicker())

// Scripted / CI — same type, never prompts
let coordinator = AppCoordinator(picker: NonInteractivePicker(assumeYes: true))
```

### Conforming Types

| Type | Module | Use |
|------|--------|-----|
| `SwiftPicker` | `SwiftPickerKit` | Real terminal interaction |
| `NonInteractivePicker` | `SwiftPickerKit` | Scripted runs; never prompts |
| `MockSwiftPicker` | `SwiftPickerTesting` | Tests; scripted responses and prompt capture |

---

## Struct: SwiftPicker

The concrete entry point conforming to `CommandLinePicker`.

```swift
public struct SwiftPicker {
    public init()
    public init(interruptBehavior: PickerInterruptBehavior)
    public init(interruptBehavior: PickerInterruptBehavior, assumeYes: Bool)
    public init(interruptBehavior: PickerInterruptBehavior, assumeYes: Bool, permissionSubmitMode: PermissionSubmitMode)
    public init(interruptBehavior: PickerInterruptBehavior, assumeYes: Bool, permissionSubmitMode: PermissionSubmitMode, theme: PickerTheme)
    public init(interruptBehavior: PickerInterruptBehavior, assumeYes: Bool, permissionSubmitMode: PermissionSubmitMode, theme: PickerTheme, singleItemMode: SingleItemSelectionMode)
}
```

### Initialization

| Initializer | Description |
|-------------|-------------|
| `init()` | Creates a picker with default terminal input handling and `.finishAsCancelled` interrupt behavior |
| `init(interruptBehavior:)` | Chooses how interrupted selection and secret input prompts finish when the host keeps running; permission prompts always ask |
| `init(interruptBehavior:assumeYes:)` | Same as above; when `assumeYes` is `true`, permission prompts are approved without asking |
| `init(interruptBehavior:assumeYes:permissionSubmitMode:)` | Also chooses whether permission answers require Enter or are accepted immediately; all three arguments are required |
| `init(interruptBehavior:assumeYes:permissionSubmitMode:theme:)` | Also chooses the `PickerTheme` for the picker's chrome; all four arguments are required |
| `init(interruptBehavior:assumeYes:permissionSubmitMode:theme:singleItemMode:)` | Also chooses how one-item selections are handled; all five arguments are required |

All initializers without `permissionSubmitMode:` use `.requireEnter`. All initializers without `theme:` use `PickerTheme.standard`. All initializers without `singleItemMode:` use `.confirm`.

### Enum: SingleItemSelectionMode

```swift
public enum SingleItemSelectionMode: Sendable {
    case confirm
    case showList
}
```

| Case | Behavior |
|------|----------|
| `confirm` | Default. `singleSelection` and `multiSelection` with exactly one item ask `Select "<item>"?` instead of drawing a one-row list. Yes selects the item; no returns `nil` or `[]`. Ignored by the `initiallySelected:` overload |
| `showList` | Shows the picker list for one item too (the behavior before this mode existed) |

Empty lists never draw a picker, whichever mode is set. See **Empty and One-Item Lists** under `CommandLineSelection`.

### Assume Yes

With `assumeYes: true`, `getPermission(prompt:)` returns `true` silently — nothing is printed or read —
so `requiredPermission(prompt:)` and `requiredPermission(prompt:flagHint:)` never throw. It also
approves the yes/no question for a one-item selection under `.confirm`, selecting the only item
without asking. Text input, secret input, displayed lists, and tree navigation still prompt. Use it to honor a `--yes` flag in a
terminal; `NonInteractivePicker(assumeYes:)` covers scripted runs. `permissionSubmitMode` has no
effect when `assumeYes` is `true`.

### Conformances

`CommandLineInput`, `CommandLinePermission`, `CommandLineSelection`, `CommandLineTreeNavigation` (and therefore `CommandLinePicker`)

### Terminal Side Effects

- Registers SIGINT/SIGTERM signal handlers during selection display, secret reads, and immediate permission reads and restores the host’s saved handlers when the prompt returns
- Each keypress triggers a full screen clear and redraw cycle
- On SIGINT or SIGTERM, restores terminal state before forwarding to the host’s saved signal action
- With the default signal action, re-raises the signal so the process terminates by SIGINT or SIGTERM (shell status 130 or 143)
- Calls a saved custom handler; preserves ignored signals without re-raising them (including hosts observing signals through a `DispatchSource`)

### Enum: PermissionSubmitMode

Controls how a live `SwiftPicker` accepts permission answers. It does not change ordinary or
secret text input, selection, or tree navigation.

```swift
public enum PermissionSubmitMode: Sendable {
    case requireEnter
    case immediate
}
```

| Case | Behavior |
|------|----------|
| `requireEnter` | Default. Reads a line after Enter; only exactly `y` or `Y` means yes. Empty input offers up to two retries, then means no; other nonempty answers mean no. |
| `immediate` | On a terminal, accepts the first `y`/`Y` or `n`/`N` keypress without Enter. Ignores other keys, including Enter. Falls back to `requireEnter` when standard input is not a terminal. |

Immediate reads temporarily disable echo and line buffering, then print the normalized answer
(`y` or `n`). Saved terminal settings are restored before forwarding SIGINT or SIGTERM to the
host. If the read ends without an answer, including interruption while the host keeps running,
permission is denied. `PickerInterruptBehavior` does not make permission prompts wait for
termination, and required permission methods throw their usual denial error rather than
`PickerInterruptedError`.

---

### Enum: PickerInterruptBehavior

```swift
public enum PickerInterruptBehavior: Sendable {
    case finishAsCancelled
    case waitForTermination
}
```

This choice applies to single/multi-selection, tree navigation, directory browsing, and secret input when the
host handles the signal and keeps the process running. The terminal is restored first in both
cases; ordinary text input and yes/no permission prompts are not governed by this setting.

| Case | Behavior |
|------|----------|
| `finishAsCancelled` | Default. Non-throwing selections return `nil` or `[]`; required selections throw `PickerInterruptedError`. Secret input returns `""`; required secret input throws `PickerInterruptedError` |
| `waitForTermination` | Blocks the calling thread until the host ends the process; further signals still reach the host’s handler |

Use `SwiftPicker(interruptBehavior: .waitForTermination)` only when the host ends the process on
every interrupt. A host that merely cancels the current command, such as a REPL, would leave the
prompt blocked indefinitely. With the default signal action, the process terminates regardless
of this setting.

### Usage Example

```swift
let picker = SwiftPicker()
let item = picker.singleSelection(prompt: "Choose:", items: ["A", "B", "C"])
let confirmed = picker.getPermission(prompt: "Continue? (y/n): ")
let name = picker.getInput(prompt: "Enter name: ")
```

---

## Best Practices

- **Depend on protocols, not `SwiftPicker`** — Use `CommandLinePicker` (or a narrower protocol like `CommandLineSelection`) as your dependency type. Instantiate `SwiftPicker()` only at the composition root.
- **Use `CommandLinePicker` for full access** — If your code needs input, permission, selection, and tree navigation, use the combined typealias as the dependency type.
- **Prefer non-throwing variants for optional flows** — `singleSelection` returns `nil` on cancel; use `requiredSingleSelection` only when cancellation is a true error.
- **`newScreen: false` still calls exit cleanup** — Even when `newScreen` is false (no alternative screen entered), `exitAlternativeScreen()` and `enableNormalInput()` are called on exit. This is safe but worth knowing.
- **`String` works directly** — `String` conforms to `DisplayablePickerItem` out of the box, so `["A", "B", "C"]` is valid for quick prototyping.
- **Multi-selection quit discards everything** — When the user presses quit in multi-selection mode, all toggled selections are lost and an empty array is returned (`nil` with `initiallySelected:`). There is no "confirm partial" behavior.
- **Swap the picker, not the call sites** — To support a `--non-interactive` flag, keep depending on `CommandLinePicker` and choose `SwiftPicker(interruptBehavior:assumeYes:)` or `NonInteractivePicker(assumeYes:)` at the composition root, passing the same `--yes` value to both. No call site needs to branch on mode.
- **Name the flag when one exists** — Prefer `getRequiredInput(prompt:flagHint: "--name")` over the plain variant in CLI tools. The message tells the user how to avoid the prompt entirely, and reads correctly interactively too.
- **Guard empty multi-selections** — `multiSelection` without `initiallySelected:` returning `[]` is indistinguishable from a deliberate empty choice. Use `requiredMultiSelection(prompt:items:flagHint:)` whenever zero items should be an error.
