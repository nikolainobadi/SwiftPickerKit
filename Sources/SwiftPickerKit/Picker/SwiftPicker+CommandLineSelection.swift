import Foundation

extension SwiftPicker: CommandLineSelection {
    /// Returns `nil` without drawing when `items` is empty. With exactly one item and
    /// `SingleItemSelectionMode.confirm`, asks a yes/no question instead of showing the list.
    public func singleSelection<Item: DisplayablePickerItem>(prompt: String, items: [Item], layout: PickerLayout<Item>, newScreen: Bool, showSelectedItemText: Bool) -> Item? {
        guard !items.isEmpty else {
            return nil
        }

        if let onlyItem = itemToConfirm(in: items) {
            return confirmSingleItem(prompt: prompt, item: onlyItem, layout: layout) ? onlyItem : nil
        }

        switch runSelection(prompt: prompt, items: items, initiallySelected: { _ in false }, layout: layout, isSingle: true, newScreen: newScreen, showSelectedItemText: showSelectedItemText) {
        case .finishSingle(let item):
            return item
        default:
            return nil
        }
    }

    /// Returns `[]` without drawing when `items` is empty. With exactly one item and
    /// `SingleItemSelectionMode.confirm`, asks a yes/no question instead of showing the list.
    public func multiSelection<Item: DisplayablePickerItem>(prompt: String, items: [Item], layout: PickerLayout<Item>, newScreen: Bool, showSelectedItemText: Bool) -> [Item] {
        guard !items.isEmpty else {
            return []
        }

        if let onlyItem = itemToConfirm(in: items) {
            return confirmSingleItem(prompt: prompt, item: onlyItem, layout: layout) ? [onlyItem] : []
        }

        switch runSelection(prompt: prompt, items: items, initiallySelected: { _ in false }, layout: layout, isSingle: false, newScreen: newScreen, showSelectedItemText: showSelectedItemText) {
        case .finishMulti(let items):
            return items ?? []
        default:
            return []
        }
    }

    /// Returns `nil` without drawing when `items` is empty. Always shows the list, even for one
    /// item, because a yes/no question can't tell "uncheck it" from "cancel".
    public func multiSelection<Item: DisplayablePickerItem>(prompt: String, items: [Item], initiallySelected: (Item) -> Bool, layout: PickerLayout<Item>, newScreen: Bool, showSelectedItemText: Bool) -> [Item]? {
        guard !items.isEmpty else {
            return nil
        }

        switch runSelection(prompt: prompt, items: items, initiallySelected: initiallySelected, layout: layout, isSingle: false, newScreen: newScreen, showSelectedItemText: showSelectedItemText) {
        case .finishMulti(let items):
            return items
        default:
            return nil
        }
    }
}

// MARK: - Single Item
private extension SwiftPicker {
    /// The only item in `items` when it should be confirmed with a yes/no prompt rather than listed.
    func itemToConfirm<Item>(in items: [Item]) -> Item? {
        guard singleItemMode == .confirm, items.count == 1 else {
            return nil
        }

        return items.first
    }

    /// Asks whether to select `item`, showing the detail text the list's right column would have.
    ///
    /// Goes through `getPermission(prompt:)`, so `assumeYes` approves it without asking. An
    /// interrupted prompt answers no.
    func confirmSingleItem<Item: DisplayablePickerItem>(prompt: String, item: Item, layout: PickerLayout<Item>) -> Bool {
        // A line-based permission read never installs the signal handlers, so an interrupt from an
        // earlier prompt would otherwise be reported for this one
        SignalHandler.clearInterruptionIfIdle()

        return getPermission(prompt: Self.confirmationPrompt(prompt: prompt, item: item, layout: layout))
    }

    /// The caller's prompt without a trailing colon, any detail text, then `Select "<name>"?`.
    static func confirmationPrompt<Item: DisplayablePickerItem>(prompt: String, item: Item, layout: PickerLayout<Item>) -> String {
        var trimmedPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        while trimmedPrompt.hasSuffix(":") {
            trimmedPrompt = String(trimmedPrompt.dropLast()).trimmingCharacters(in: .whitespacesAndNewlines)
        }

        let detail: String = switch layout {
        case .singleColumn: ""
        case .twoColumnStatic(let detailText): detailText
        case .twoColumnDynamic(let detailForItem): detailForItem(item)
        }

        let lines = [trimmedPrompt, detail.trimmingCharacters(in: .whitespacesAndNewlines), "Select \"\(item.displayName)\"?"]

        return lines.filter { !$0.isEmpty }.joined(separator: "\n")
    }
}

// MARK: - Private Methods
private extension SwiftPicker {
    @discardableResult
    func runSelection<Item: DisplayablePickerItem>(
        prompt: String,
        items: [Item],
        initiallySelected: (Item) -> Bool,
        layout: PickerLayout<Item>,
        isSingle: Bool,
        newScreen: Bool,
        showSelectedItemText: Bool = true
    ) -> SelectionOutcome<Item> {
        prepareScreen(newScreen: newScreen)
        let baseState = makeBaseState(
            items: items,
            initiallySelected: initiallySelected,
            prompt: prompt,
            isSingle: isSingle,
            showSelectedItemText: showSelectedItemText
        )

        switch layout {
        case .singleColumn:
            return runSingleColumnSelection(state: baseState, isSingle: isSingle)
        case .twoColumnStatic(let detailText):
            return runTwoColumnStaticSelection(
                leftState: baseState,
                detailText: detailText,
                isSingle: isSingle
            )
        case .twoColumnDynamic(let detailForItem):
            return runTwoColumnDynamicSelection(
                leftState: baseState,
                detailForItem: detailForItem,
                isSingle: isSingle
            )
        }
    }

    func prepareScreen(newScreen: Bool) {
        if newScreen {
            pickerInput.enterAlternativeScreen()
        }

        pickerInput.cursorOff()
        pickerInput.clearScreen()
        pickerInput.moveToHome()
    }

    func makeBaseState<Item: DisplayablePickerItem>(
        items: [Item],
        initiallySelected: (Item) -> Bool,
        prompt: String,
        isSingle: Bool,
        showSelectedItemText: Bool
    ) -> SelectionState<Item> {
        let options = items.map { Option(item: $0, isSelected: initiallySelected($0)) }

        return SelectionState(
            options: options,
            prompt: prompt,
            isSingleSelection: isSingle,
            showSelectedItemText: showSelectedItemText
        )
    }

    func runSingleColumnSelection<Item: DisplayablePickerItem>(
        state: SelectionState<Item>,
        isSingle: Bool
    ) -> SelectionOutcome<Item> {
        let renderer = SingleColumnRenderer<Item>(theme: theme, styler: styler)

        if isSingle {
            let behavior = SingleSelectionBehavior<Item>()
            return captureSelection(state: state, behavior: behavior, renderer: renderer)
        }

        let behavior = MultiSelectionBehavior<Item>()
        return captureSelection(state: state, behavior: behavior, renderer: renderer)
    }

    func runTwoColumnStaticSelection<Item: DisplayablePickerItem>(
        leftState: SelectionState<Item>,
        detailText: String,
        isSingle: Bool
    ) -> SelectionOutcome<Item> {
        let state = TwoColumnStaticTextState(
            leftState: leftState,
            rightText: detailText
        )
        let renderer = TwoColumnStaticTextRenderer<Item>(theme: theme, styler: styler)

        if isSingle {
            let behavior = TwoColumnStaticTextSingleBehavior<Item>()
            return captureSelection(state: state, behavior: behavior, renderer: renderer)
        }

        let behavior = TwoColumnStaticTextMultiBehavior<Item>()
        return captureSelection(state: state, behavior: behavior, renderer: renderer)
    }

    func runTwoColumnDynamicSelection<Item: DisplayablePickerItem>(
        leftState: SelectionState<Item>,
        detailForItem: @escaping (Item) -> String,
        isSingle: Bool
    ) -> SelectionOutcome<Item> {
        let state = TwoColumnDynamicDetailState(
            leftState: leftState,
            detailForItem: detailForItem
        )
        let renderer = TwoColumnDynamicDetailRenderer<Item>(theme: theme, styler: styler)

        if isSingle {
            let behavior = TwoColumnDynamicDetailSingleBehavior<Item>()
            return captureSelection(state: state, behavior: behavior, renderer: renderer)
        }

        let behavior = TwoColumnDynamicDetailMultiBehavior<Item>()
        return captureSelection(state: state, behavior: behavior, renderer: renderer)
    }

    func captureSelection<Behavior, Renderer>(
        state: Behavior.State,
        behavior: Behavior,
        renderer: Renderer
    ) -> SelectionOutcome<Behavior.Item> where
        Behavior: SelectionBehavior,
        Renderer: ContentRenderer,
        Behavior.State == Renderer.State,
        Behavior.Item == Renderer.Item {
        let handler = SelectionHandler(
            state: state,
            pickerInput: pickerInput,
            behavior: behavior,
            renderer: renderer,
            waitForTermination: waitForTermination
        )
        return handler.captureUserInput()
    }
}
