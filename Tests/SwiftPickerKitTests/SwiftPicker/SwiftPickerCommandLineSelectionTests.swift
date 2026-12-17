import Foundation
import Testing
@testable import SwiftPickerKit

@Suite(.signalState)
struct SwiftPickerCommandLineSelectionTests {
    @Test
    func `Starting values empty`() {
        let (_, pickerInput) = makeSUT()
        #expect(pickerInput.writtenText.isEmpty)
        #expect(pickerInput.moveToCalls.isEmpty)
    }

    @Test
    func `Returns selected item when user confirms choice`() {
        let items = ["First", "Second"]
        let (sut, pickerInput) = makeSUT()
        let selection: CommandLineSelection = sut

        pickerInput.pressKey = true
        pickerInput.enqueueSpecialChar(.enter)

        let result = selection.singleSelection(
            prompt: "Pick one",
            items: items,
            layout: .singleColumn,
            newScreen: false,
            showSelectedItemText: true
        )

        #expect(result == items[0])
    }

    @Test
    func `Returns nil when user quits selection`() {
        let items = ["Alpha", "Beta"]
        let (sut, pickerInput) = makeSUT()
        let selection: CommandLineSelection = sut

        pickerInput.pressKey = true
        pickerInput.enqueueSpecialChar(.quit)

        let result = selection.singleSelection(
            prompt: "Pick one",
            items: items,
            layout: .singleColumn,
            newScreen: false,
            showSelectedItemText: true
        )

        #expect(result == nil)
    }

    @Test
    func `Throws error when user quits required selection`() {
        let items = ["Red", "Blue"]
        let (sut, pickerInput) = makeSUT()
        let selection: CommandLineSelection = sut

        pickerInput.pressKey = true
        pickerInput.enqueueSpecialChar(.quit)

        #expect(throws: SwiftPickerError.self) {
            _ = try selection.requiredSingleSelection(
                prompt: "Pick color",
                items: items,
                layout: .singleColumn,
                newScreen: false,
                showSelectedItemText: true
            )
        }
    }

    @Test
    func `Returns multiple selected items when confirmed`() {
        let items = ["One", "Two", "Three"]
        let (sut, pickerInput) = makeSUT()
        let selection: CommandLineSelection = sut

        pickerInput.pressKey = true
        pickerInput.enqueueSpecialChar(.space)
        pickerInput.enqueueDirectionKey(.down)
        pickerInput.enqueueSpecialChar(.space)
        pickerInput.enqueueSpecialChar(.enter)

        let result = selection.multiSelection(
            prompt: "Pick many",
            items: items,
            layout: .singleColumn,
            newScreen: false,
            showSelectedItemText: true
        )

        #expect(result.count == 2)
        #expect(result.contains(items[0]))
        #expect(result.contains(items[1]))
    }

    @Test
    func `Returns empty array when user quits multi-selection`() {
        let items = ["Spring", "Summer"]
        let (sut, pickerInput) = makeSUT()
        let selection: CommandLineSelection = sut

        pickerInput.pressKey = true
        pickerInput.enqueueSpecialChar(.quit)

        let result = selection.multiSelection(
            prompt: "Pick seasons",
            items: items,
            layout: .singleColumn,
            newScreen: false,
            showSelectedItemText: true
        )

        #expect(result.isEmpty)
    }
}

// MARK: - Empty Lists
extension SwiftPickerCommandLineSelectionTests {
    @Test
    func `Single selection with no items returns nil without drawing`() {
        let (sut, pickerInput, textInput) = makeSUT(singleItemMode: .confirm)

        let result = sut.singleSelection(prompt: "Pick one", items: [String](), layout: .singleColumn, newScreen: true, showSelectedItemText: true)

        #expect(result == nil)
        #expect(pickerInput.writtenText.isEmpty)
        #expect(pickerInput.moveToCalls.isEmpty)
        #expect(textInput.capturedPermissionPrompts.isEmpty)
    }

    @Test
    func `Multi selection with no items returns an empty array without drawing`() {
        let (sut, pickerInput, textInput) = makeSUT(singleItemMode: .confirm)

        let result = sut.multiSelection(prompt: "Pick many", items: [String](), layout: .singleColumn, newScreen: true, showSelectedItemText: true)

        #expect(result.isEmpty)
        #expect(pickerInput.writtenText.isEmpty)
        #expect(pickerInput.moveToCalls.isEmpty)
        #expect(textInput.capturedPermissionPrompts.isEmpty)
    }

    @Test
    func `Required single selection with no items throws PickerNoItemsError`() {
        let (sut, pickerInput, _) = makeSUT(singleItemMode: .confirm)

        #expect(throws: PickerNoItemsError(prompt: "Pick one")) {
            _ = try sut.requiredSingleSelection(prompt: "Pick one", items: [String](), layout: .singleColumn, newScreen: false, showSelectedItemText: true)
        }
        #expect(pickerInput.writtenText.isEmpty)
    }

    @Test
    func `PickerNoItemsError names the prompt`() {
        #expect(PickerNoItemsError(prompt: "Pick one").localizedDescription == "No options available for \"Pick one\".")
    }
}

// MARK: - One Item, Confirm Mode
extension SwiftPickerCommandLineSelectionTests {
    @Test
    func `Approving a single selection with one item returns it after one permission prompt`() {
        let (sut, pickerInput, textInput) = makeSUT(singleItemMode: .confirm, permissionResponses: [true])

        let result = sut.singleSelection(prompt: "Pick one", items: ["Only"], layout: .singleColumn, newScreen: true, showSelectedItemText: true)

        #expect(result == "Only")
        #expect(textInput.capturedPermissionPrompts.count == 1)
        #expect(pickerInput.writtenText.isEmpty)
    }

    @Test
    func `Denying a single selection with one item returns nil`() {
        let (sut, _, _) = makeSUT(singleItemMode: .confirm, permissionResponses: [false])

        let result = sut.singleSelection(prompt: "Pick one", items: ["Only"], layout: .singleColumn, newScreen: true, showSelectedItemText: true)

        #expect(result == nil)
    }

    @Test
    func `Approving a multi selection with one item returns it`() {
        let (sut, pickerInput, _) = makeSUT(singleItemMode: .confirm, permissionResponses: [true])

        let result = sut.multiSelection(prompt: "Pick many", items: ["Only"], layout: .singleColumn, newScreen: true, showSelectedItemText: true)

        #expect(result == ["Only"])
        #expect(pickerInput.writtenText.isEmpty)
    }

    @Test
    func `Denying a multi selection with one item returns an empty array`() {
        let (sut, _, _) = makeSUT(singleItemMode: .confirm, permissionResponses: [false])

        let result = sut.multiSelection(prompt: "Pick many", items: ["Only"], layout: .singleColumn, newScreen: true, showSelectedItemText: true)

        #expect(result.isEmpty)
    }

    @Test
    func `Required single selection with one item throws selectionCancelled when denied`() {
        let (sut, _, _) = makeSUT(singleItemMode: .confirm, permissionResponses: [false])

        #expect(throws: SwiftPickerError.selectionCancelled) {
            _ = try sut.requiredSingleSelection(prompt: "Pick one", items: ["Only"], layout: .singleColumn, newScreen: false, showSelectedItemText: true)
        }
    }

    @Test
    func `assumeYes selects the only item without asking`() {
        let (sut, pickerInput, textInput) = makeSUT(singleItemMode: .confirm, assumeYes: true)

        let result = sut.singleSelection(prompt: "Pick one", items: ["Only"], layout: .singleColumn, newScreen: true, showSelectedItemText: true)

        #expect(result == "Only")
        #expect(textInput.capturedPermissionPrompts.isEmpty)
        #expect(pickerInput.writtenText.isEmpty)
    }

    @Test
    func `Confirm prompt names the item and drops the trailing colon`() {
        let (sut, _, textInput) = makeSUT(singleItemMode: .confirm)

        _ = sut.singleSelection(prompt: "Choose a branch: ", items: ["main"], layout: .singleColumn, newScreen: true, showSelectedItemText: true)

        #expect(textInput.capturedPermissionPrompts == ["Choose a branch\nSelect \"main\"?"])
    }

    @Test
    func `Two-column dynamic confirm prompt includes the item's detail`() {
        let (sut, _, textInput) = makeSUT(singleItemMode: .confirm)

        _ = sut.singleSelection(prompt: "Choose", items: ["main"], layout: .twoColumnDynamic { "Details for \($0)" }, newScreen: true, showSelectedItemText: true)

        #expect(textInput.capturedPermissionPrompts == ["Choose\nDetails for main\nSelect \"main\"?"])
    }

    @Test
    func `Two-column static confirm prompt includes the detail text`() {
        let (sut, _, textInput) = makeSUT(singleItemMode: .confirm)

        _ = sut.multiSelection(prompt: "Choose:", items: ["main"], layout: .twoColumnStatic(detailText: "Shared detail"), newScreen: true, showSelectedItemText: true)

        #expect(textInput.capturedPermissionPrompts == ["Choose\nShared detail\nSelect \"main\"?"])
    }
}

// MARK: - One Item, Show List Mode
extension SwiftPickerCommandLineSelectionTests {
    @Test
    func `Show list mode with one item shows the list and returns the item on Enter`() {
        let (sut, pickerInput, textInput) = makeSUT(singleItemMode: .showList)

        pickerInput.pressKey = true
        pickerInput.enqueueSpecialChar(.enter)

        let result = sut.singleSelection(prompt: "Pick one", items: ["Only"], layout: .singleColumn, newScreen: false, showSelectedItemText: true)

        #expect(result == "Only")
        #expect(textInput.capturedPermissionPrompts.isEmpty)
        #expect(!pickerInput.writtenText.isEmpty)
    }

    @Test
    func `Two or more items show the list in confirm mode`() {
        let (sut, pickerInput, textInput) = makeSUT(singleItemMode: .confirm)

        pickerInput.pressKey = true
        pickerInput.enqueueSpecialChar(.enter)

        let result = sut.singleSelection(prompt: "Pick one", items: ["First", "Second"], layout: .singleColumn, newScreen: false, showSelectedItemText: true)

        #expect(result == "First")
        #expect(textInput.capturedPermissionPrompts.isEmpty)
        #expect(!pickerInput.writtenText.isEmpty)
    }
}

// MARK: - Initially Selected Items
extension SwiftPickerCommandLineSelectionTests {
    @Test
    func `Confirming straight away returns the initially selected items in list order`() {
        let (sut, pickerInput) = makeSUT()
        pickerInput.enqueue([.enter])

        #expect(editSelection(on: sut, items: ["A", "B", "C"], initial: ["C", "A"]) == ["A", "C"])
    }

    @Test
    func `Space unchecks an initially selected item`() {
        let (sut, pickerInput) = makeSUT()
        pickerInput.enqueue([.space, .enter])

        #expect(editSelection(on: sut, items: ["A", "B"], initial: ["A", "B"]) == ["B"])
    }

    @Test
    func `Space checks an item that did not start selected`() {
        let (sut, pickerInput) = makeSUT()
        pickerInput.enqueue([.space, .enter])

        #expect(editSelection(on: sut, items: ["A", "B"], initial: ["B"]) == ["A", "B"])
    }

    @Test
    func `Unchecking every item returns an empty array`() {
        let (sut, pickerInput) = makeSUT()
        pickerInput.enqueue([.space, .enter])

        #expect(editSelection(on: sut, items: ["A", "B"], initial: ["A"]) == [])
    }

    @Test
    func `Quitting an edited selection returns nil`() {
        let (sut, pickerInput) = makeSUT()
        pickerInput.enqueue([.quit])

        #expect(editSelection(on: sut, items: ["A", "B"], initial: ["A"]) == nil)
    }

    @Test
    func `Interrupting an edited selection returns nil`() {
        withIgnoredInterrupts {
            let (sut, pickerInput) = makeSUT()
            pickerInput.onKeyPressed = deliverInterrupt

            #expect(editSelection(on: sut, items: ["A", "B"], initial: ["A"]) == nil)
        }
    }

    @Test
    func `Editing a selection with no items returns nil without drawing`() {
        let (sut, pickerInput, textInput) = makeSUT(singleItemMode: .confirm)

        #expect(editSelection(on: sut, items: [], initial: []) == nil)
        #expect(pickerInput.writtenText.isEmpty)
        #expect(pickerInput.moveToCalls.isEmpty)
        #expect(textInput.capturedPermissionPrompts.isEmpty)
    }

    @Test(arguments: [false, true])
    func `Editing a selection with one item shows the list in confirm mode`(assumeYes: Bool) {
        let (sut, pickerInput, textInput) = makeSUT(singleItemMode: .confirm, assumeYes: assumeYes)
        pickerInput.enqueue([.space, .enter])

        #expect(editSelection(on: sut, items: ["Only"], initial: ["Only"]) == [])
        #expect(textInput.capturedPermissionPrompts.isEmpty)
        #expect(!pickerInput.writtenText.isEmpty)
    }

    @Test
    func `Initially selected items are drawn checked in a single column`() {
        expectInitialItemsDrawnChecked(layout: .singleColumn)
    }

    @Test
    func `Initially selected items are drawn checked beside static detail`() {
        expectInitialItemsDrawnChecked(layout: .twoColumnStatic(detailText: "Detail"))
    }

    @Test
    func `Initially selected items are drawn checked beside dynamic detail`() {
        expectInitialItemsDrawnChecked(layout: .twoColumnDynamic { "Detail for \($0)" })
    }

    @Test
    func `Convenience overloads pass the initial selection along`() {
        let (sut, pickerInput) = makeSUT()
        let selection: CommandLineSelection = sut
        pickerInput.enqueue([.enter, .enter])

        #expect(selection.multiSelection(prompt: "Edit", items: ["A", "B"], initiallySelected: { $0 == "B" }) == ["B"])
        #expect(selection.multiSelection("Edit", items: ["A", "B"], initiallySelected: { $0 == "A" }) == ["A"])
    }
}

// MARK: - Interrupts
extension SwiftPickerCommandLineSelectionTests {
    @Test
    func `Interrupted confirm prompt makes required selection throw PickerInterruptedError`() {
        withIgnoredInterrupts {
            let (sut, _, _) = makeSUT(singleItemMode: .confirm, permissionResponses: [false], onPermissionRead: deliverInterrupt)

            #expect(throws: PickerInterruptedError()) {
                _ = try sut.requiredSingleSelection(prompt: "Pick one", items: ["Only"], layout: .singleColumn, newScreen: false, showSelectedItemText: true)
            }
        }
    }

    // A .requireEnter read installs no handlers, so a stale interrupt must not be reported for it
    @Test
    func `Line-read confirm prompt ignores an interrupt from an earlier prompt`() {
        withIgnoredInterrupts {
            SignalHandler.setupSignalHandlers(cleanup: {})
            deliverInterrupt()
            SignalHandler.removeSignalHandlers()
            #expect(SignalHandler.wasInterrupted)

            let (sut, _, _) = makeSUT(singleItemMode: .confirm, permissionResponses: [false])

            #expect(throws: SwiftPickerError.selectionCancelled) {
                _ = try sut.requiredSingleSelection(prompt: "Pick one", items: ["Only"], layout: .singleColumn, newScreen: false, showSelectedItemText: true)
            }
        }
    }
}

// MARK: - Helpers
private extension SwiftPickerCommandLineSelectionTests {
    func editSelection(on sut: SwiftPicker, items: [String], initial: Set<String>, layout: PickerLayout<String> = .singleColumn) -> [String]? {
        return sut.multiSelection(prompt: "Edit", items: items, initiallySelected: { initial.contains($0) }, layout: layout, newScreen: false, showSelectedItemText: true)
    }

    /// Quits straight away, so every marker written comes from the first frame.
    func expectInitialItemsDrawnChecked(layout: PickerLayout<String>, sourceLocation: SourceLocation = #_sourceLocation) {
        let (sut, pickerInput) = makeSUT()
        pickerInput.enqueue([.quit])

        _ = editSelection(on: sut, items: ["A", "B", "C"], initial: ["A", "C"], layout: layout)

        let markers = pickerInput.writtenText.compactMap { text in ["●", "○"].first { text.contains($0) } }
        #expect(markers == ["●", "○", "●"], sourceLocation: sourceLocation)
    }
}

private extension MockPickerInput {
    func enqueue(_ chars: [SpecialChar]) {
        pressKey = true
        chars.forEach(enqueueSpecialChar)
    }
}

// MARK: - SUT
private extension SwiftPickerCommandLineSelectionTests {
    func makeSUT() -> (SwiftPicker, MockPickerInput) {
        let (sut, pickerInput, _) = makeSUT(singleItemMode: .showList)
        return (sut, pickerInput)
    }

    func makeSUT(singleItemMode: SingleItemSelectionMode, assumeYes: Bool = false, permissionResponses: [Bool] = [], onPermissionRead: (() -> Void)? = nil) -> (SwiftPicker, MockPickerInput, MockTextInput) {
        let pickerInput = MockPickerInput()
        let textInput = MockTextInput(permissionResponses: permissionResponses, onPermissionRead: onPermissionRead)
        let sut = SwiftPicker(textInput: textInput, pickerInput: pickerInput, waitForTermination: nil, assumeYes: assumeYes, theme: .standard, styler: PickerStyler(colorEnabled: true), singleItemMode: singleItemMode)
        return (sut, pickerInput, textInput)
    }
}
