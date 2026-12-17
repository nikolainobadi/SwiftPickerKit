/// How a `SwiftPicker` selection prompt handles a list with exactly one item.
///
/// Set through `SwiftPicker(interruptBehavior:assumeYes:permissionSubmitMode:theme:singleItemMode:)`.
/// Mocks and `NonInteractivePicker` don't show the yes/no prompt; they answer one-item lists the
/// same way they answer longer ones. The `multiSelection` overload with `initiallySelected:` ignores
/// this mode and always shows the list.
public enum SingleItemSelectionMode: Sendable {
    /// Asks a yes/no question about the only item instead of showing a one-row list. Yes selects
    /// the item; no returns `nil` (or an empty array) as if the user quit. The default.
    ///
    /// The question goes through `getPermission(prompt:)`, so `assumeYes: true` selects the item
    /// without asking, and `PermissionSubmitMode` decides whether the answer needs Enter.
    case confirm

    /// Shows the picker list as usual, even for one item.
    case showList
}
