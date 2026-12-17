public struct SwiftPicker {
    internal let textInput: TextInput
    internal let pickerInput: PickerInput

    /// Called when an interrupted prompt finishes, before it returns; `nil` finishes as cancelled
    /// straight away. See `PickerInterruptBehavior`.
    internal let waitForTermination: (() -> Void)?

    /// When `true`, permission prompts return `true` without asking. See
    /// `init(interruptBehavior:assumeYes:)`.
    internal let assumeYes: Bool

    /// Colors for the picker's chrome. See `init(interruptBehavior:assumeYes:permissionSubmitMode:theme:)`.
    internal let theme: PickerTheme

    /// Applies styles, dropping colors when standard output doesn't support them.
    internal let styler: PickerStyler

    /// Whether a one-item selection asks yes/no or shows the list. See
    /// `init(interruptBehavior:assumeYes:permissionSubmitMode:theme:singleItemMode:)`.
    internal let singleItemMode: SingleItemSelectionMode

    internal init(textInput: TextInput, pickerInput: PickerInput, waitForTermination: (() -> Void)?, assumeYes: Bool, theme: PickerTheme, styler: PickerStyler, singleItemMode: SingleItemSelectionMode) {
        self.textInput = textInput
        self.pickerInput = pickerInput
        self.waitForTermination = waitForTermination
        self.assumeYes = assumeYes
        self.theme = theme
        self.styler = styler
        self.singleItemMode = singleItemMode
    }
}

// MARK: - Init
public extension SwiftPicker {
    /// Creates a picker whose interrupted prompts finish as if the user quit.
    init() {
        self.init(interruptBehavior: .finishAsCancelled)
    }

    /// Creates a picker with the given interrupt response; permission prompts are always asked.
    init(interruptBehavior: PickerInterruptBehavior) {
        self.init(interruptBehavior: interruptBehavior, assumeYes: false)
    }

    /// Creates a picker that can approve every permission prompt, as a `--yes` flag promises.
    init(interruptBehavior: PickerInterruptBehavior, assumeYes: Bool) {
        self.init(interruptBehavior: interruptBehavior, assumeYes: assumeYes, permissionSubmitMode: .requireEnter)
    }

    /// Creates a picker with the given way of accepting permission answers and the standard theme.
    init(interruptBehavior: PickerInterruptBehavior, assumeYes: Bool, permissionSubmitMode: PermissionSubmitMode) {
        self.init(interruptBehavior: interruptBehavior, assumeYes: assumeYes, permissionSubmitMode: permissionSubmitMode, theme: .standard)
    }

    /// Creates a picker drawn in `theme`'s colors that confirms one-item lists with a yes/no question.
    init(interruptBehavior: PickerInterruptBehavior, assumeYes: Bool, permissionSubmitMode: PermissionSubmitMode, theme: PickerTheme) {
        self.init(interruptBehavior: interruptBehavior, assumeYes: assumeYes, permissionSubmitMode: permissionSubmitMode, theme: theme, singleItemMode: .confirm)
    }

    /// Creates a picker with every option set explicitly.
    ///
    /// - `assumeYes`: `getPermission(prompt:)` returns `true` without printing or reading, so
    ///   `requiredPermission` never throws and `permissionSubmitMode` has no effect. Text, secret,
    ///   selection, and tree prompts still ask as usual.
    /// - `permissionSubmitMode`: `.immediate` takes a permission answer on the `y` or `n` keypress.
    /// - `theme`: colors are left out when standard output isn't a terminal, `NO_COLOR` is non-empty,
    ///   or `TERM` is `dumb`; bold, dim, and underline are still drawn. `StyledPickerItem` rows use
    ///   their own style.
    /// - `singleItemMode`: `.confirm`, the default for every other initializer, turns a one-item
    ///   `singleSelection` or `multiSelection` into a permission prompt, so `assumeYes` selects the
    ///   item. The `multiSelection` overload with `initiallySelected:` ignores both settings and
    ///   always shows the list. Empty lists never draw a picker: optional selections return `nil` or `[]`, and
    ///   required ones throw `PickerNoItemsError`.
    ///
    /// - Parameters:
    ///   - interruptBehavior: Whether interrupted prompts finish as cancelled or wait for the host
    ///     to end the process
    ///   - assumeYes: Whether permission prompts, including one-item confirmations, are approved
    ///     without asking
    ///   - permissionSubmitMode: Whether a permission answer needs Enter or is taken on the keypress
    ///   - theme: The colors for the picker's own chrome; pass `.standard` for the default look
    ///   - singleItemMode: Whether a one-item selection asks yes/no or shows the list
    init(interruptBehavior: PickerInterruptBehavior, assumeYes: Bool, permissionSubmitMode: PermissionSubmitMode, theme: PickerTheme, singleItemMode: SingleItemSelectionMode) {
        let waitForTermination: (() -> Void)? = switch interruptBehavior {
        case .finishAsCancelled: nil
        case .waitForTermination: { SignalHandler.parkUntilTermination() }
        }

        let styler = PickerStyler(colorEnabled: PickerColorSupport.isEnabledForStandardOutput)

        self.init(textInput: DefaultTextInput(permissionSubmitMode: permissionSubmitMode), pickerInput: DefaultPickerInput(), waitForTermination: waitForTermination, assumeYes: assumeYes, theme: theme, styler: styler, singleItemMode: singleItemMode)
    }
}

// MARK: - Dependencies (unchanged)
enum Direction {
    case up, down, left, right
}

enum SpecialChar {
    case enter, space, quit, backspace
}

protocol TextInput {
    func getInput(_ prompt: String) -> String
    func getSecretInput(_ prompt: String) -> String
    func getPermission(_ prompt: String) -> Bool
}

protocol PickerInput {
    func cursorOff()
    func moveRight()
    func moveToHome()
    func clearBuffer()
    func clearScreen()
    func enableNormalInput()
    func keyPressed() -> Bool
    func write(_ text: String)
    func exitAlternativeScreen()
    func enterAlternativeScreen()
    func moveTo(_ row: Int, _ col: Int)
    func readDirectionKey() -> Direction?
    func readSpecialChar() -> SpecialChar?
    func readCursorPos() -> (row: Int, col: Int)
    func readScreenSize() -> (rows: Int, cols: Int)
}
