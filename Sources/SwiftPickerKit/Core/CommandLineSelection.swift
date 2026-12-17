/// Interactive single- and multi-selection pickers.
///
/// Arrow keys move, Enter confirms, and `q` cancels; in multi-selection, Space toggles an item.
/// Ctrl+C or SIGTERM, when the host keeps running, finishes as a cancel or blocks, per
/// `PickerInterruptBehavior`. `PickerLayout` selects a single-column or two-column layout.
public protocol CommandLineSelection {
    /// Displays a picker for selecting a single item.
    ///
    /// - Parameters:
    ///   - prompt: Text displayed at the top of the picker
    ///   - items: The items to choose from
    ///   - layout: Single-column or two-column layout
    ///   - newScreen: If `true`, uses the alternate screen buffer
    ///   - showSelectedItemText: If `true`, shows selected item text in the header
    /// - Returns: The selected item, or `nil` if cancelled
    func singleSelection<Item: DisplayablePickerItem>(prompt: String, items: [Item], layout: PickerLayout<Item>, newScreen: Bool, showSelectedItemText: Bool) -> Item?

    /// Displays a picker for selecting multiple items.
    ///
    /// - Parameters:
    ///   - prompt: Text displayed at the top of the picker
    ///   - items: The items to choose from
    ///   - layout: Single-column or two-column layout
    ///   - newScreen: If `true`, uses the alternate screen buffer
    ///   - showSelectedItemText: If `true`, shows selected item text in the header
    /// - Returns: The selected items; empty if cancelled or nothing was selected
    func multiSelection<Item: DisplayablePickerItem>(prompt: String, items: [Item], layout: PickerLayout<Item>, newScreen: Bool, showSelectedItemText: Bool) -> [Item]

    /// Displays a multi-selection picker with some items already checked, for editing an earlier choice.
    ///
    /// Unlike `multiSelection(prompt:items:layout:newScreen:showSelectedItemText:)`, the result
    /// tells "unchecked everything" (`[]`) apart from "didn't answer" (`nil`). One item always
    /// shows the list, whatever `SingleItemSelectionMode` or `assumeYes` say.
    ///
    /// ```swift
    /// guard let edited = picker.multiSelection(prompt: "Languages", items: languages, initiallySelected: { saved.contains($0) }) else {
    ///     return // cancelled: keep the saved choice
    /// }
    ///
    /// save(edited) // may be empty
    /// ```
    ///
    /// - Parameters:
    ///   - prompt: Text displayed at the top of the picker
    ///   - items: The items to choose from
    ///   - initiallySelected: Returns `true` for each item that should start checked
    ///   - layout: Single-column or two-column layout
    ///   - newScreen: If `true`, uses the alternate screen buffer
    ///   - showSelectedItemText: If `true`, shows selected item text in the header
    /// - Returns: The checked items in list order, empty if nothing was checked; `nil` if
    ///   cancelled, interrupted, unable to prompt, or `items` is empty
    func multiSelection<Item: DisplayablePickerItem>(prompt: String, items: [Item], initiallySelected: (Item) -> Bool, layout: PickerLayout<Item>, newScreen: Bool, showSelectedItemText: Bool) -> [Item]?
}

// MARK: - CommandLineSelection Convenience
public extension CommandLineSelection {
    /// Convenience overload with default parameter values.
    func singleSelection<Item: DisplayablePickerItem>(prompt: String, items: [Item], layout: PickerLayout<Item> = .singleColumn, newScreen: Bool = true, showSelectedItemText: Bool = true) -> Item? {
        return singleSelection(prompt: prompt, items: items, layout: layout, newScreen: newScreen, showSelectedItemText: showSelectedItemText)
    }

    /// Convenience overload with unlabeled prompt parameter.
    func singleSelection<Item: DisplayablePickerItem>(_ prompt: String, items: [Item], layout: PickerLayout<Item> = .singleColumn, newScreen: Bool = true, showSelectedItemText: Bool = true) -> Item? {
        return singleSelection(prompt: prompt, items: items, layout: layout, newScreen: newScreen, showSelectedItemText: showSelectedItemText)
    }

    /// Displays a single-selection picker and throws if nothing is selected.
    ///
    /// - Throws: `PickerNoItemsError` if `items` is empty; `PickerInterruptedError` if interrupted;
    ///   otherwise `SwiftPickerError.selectionCancelled`
    /// - Returns: The selected item
    func requiredSingleSelection<Item: DisplayablePickerItem>(prompt: String, items: [Item], layout: PickerLayout<Item>, newScreen: Bool, showSelectedItemText: Bool) throws -> Item {
        guard !items.isEmpty else {
            throw PickerNoItemsError(prompt: prompt)
        }

        guard let value = singleSelection(prompt: prompt, items: items, layout: layout, newScreen: newScreen, showSelectedItemText: showSelectedItemText) else {
            if let interruption = PickerInterruptedError.interruption(for: self) {
                throw interruption
            }

            throw SwiftPickerError.selectionCancelled
        }
        return value
    }

    /// Convenience overload of `requiredSingleSelection(prompt:items:layout:newScreen:showSelectedItemText:)`.
    func requiredSingleSelection<Item: DisplayablePickerItem>(_ prompt: String, items: [Item], layout: PickerLayout<Item> = .singleColumn, newScreen: Bool = true, showSelectedItemText: Bool = true) throws -> Item {
        return try requiredSingleSelection(prompt: prompt, items: items, layout: layout, newScreen: newScreen, showSelectedItemText: showSelectedItemText)
    }

    /// Convenience overload with default parameter values.
    func multiSelection<Item: DisplayablePickerItem>(prompt: String, items: [Item], layout: PickerLayout<Item> = .singleColumn, newScreen: Bool = true, showSelectedItemText: Bool = true) -> [Item] {
        return multiSelection(prompt: prompt, items: items, layout: layout, newScreen: newScreen, showSelectedItemText: showSelectedItemText)
    }

    /// Convenience overload with unlabeled prompt parameter.
    func multiSelection<Item: DisplayablePickerItem>(_ prompt: String, items: [Item], layout: PickerLayout<Item> = .singleColumn, newScreen: Bool = true, showSelectedItemText: Bool = true) -> [Item] {
        return multiSelection(prompt: prompt, items: items, layout: layout, newScreen: newScreen, showSelectedItemText: showSelectedItemText)
    }

    // Leaves out `showSelectedItemText` on purpose: with the requirement's full signature, this would
    // satisfy it, and a conformer missing the method would compile and then call itself forever.
    /// Convenience overload with default parameter values that shows selected item text in the header.
    ///
    /// To hide that text, use the unlabeled-prompt overload or pass every argument.
    func multiSelection<Item: DisplayablePickerItem>(prompt: String, items: [Item], initiallySelected: (Item) -> Bool, layout: PickerLayout<Item> = .singleColumn, newScreen: Bool = true) -> [Item]? {
        return multiSelection(prompt: prompt, items: items, initiallySelected: initiallySelected, layout: layout, newScreen: newScreen, showSelectedItemText: true)
    }

    /// Convenience overload with unlabeled prompt parameter.
    func multiSelection<Item: DisplayablePickerItem>(_ prompt: String, items: [Item], initiallySelected: (Item) -> Bool, layout: PickerLayout<Item> = .singleColumn, newScreen: Bool = true, showSelectedItemText: Bool = true) -> [Item]? {
        return multiSelection(prompt: prompt, items: items, initiallySelected: initiallySelected, layout: layout, newScreen: newScreen, showSelectedItemText: showSelectedItemText)
    }
}
