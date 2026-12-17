import Foundation
import ArgumentParser
import SwiftPickerKit

/// Interactive demo of SwiftPickerKit; run with `--help` to list the subcommands.
@main
struct SwiftPickerDemo: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Test tool for SwiftPickerKit",
        subcommands: [
            SingleSelection.self,
            MultiSelection.self,
            DynamicDetail.self,
            Choose.self,
            Browse.self,
            SecretInput.self,
            Colors.self
        ]
    )
}

// MARK: - Shared Helpers

extension SwiftPickerDemo {
    /// Multi-line prompt for single-selection demos.
    static var singlePrompt: String {
        """
        Choose your favorite language to personalize your experience.
        Your choice helps tailor future suggestions, examples, and project
        templates based on what you prefer most.
        """
    }

    /// Multi-line prompt for multi-selection demos.
    static var multiPrompt: String {
        """
        Select any languages you work with regularly.
        Your selections help build a customized toolkit, feature set,
        and workflow recommendations tuned to you.
        """
    }

    /// Right-column text for `.twoColumnStatic`; it stays the same for every item.
    static var staticDetailText: String {
        """
        This is my own custom detail text.

        The purpose of this text is to give more information
        to the user as they use my awesome new tool.

        This text is static, so it should remain the same
        regardless of which item in the first column is
        currently selected.
        """
    }

    /// Runs a single-selection demo, optional or required.
    static func runSingleDemo(layout: PickerLayout<TestItem>, required: Bool, small: Bool, listOptions: DemoListOptions = DemoListOptions()) throws {
        let picker = makePicker(singleItemMode: listOptions.singleItemMode)
        let items = listOptions.items(from: small ? TestItem.smallList : TestItem.largeList)
        let prompt = singlePrompt

        if required {
            // Use when a selection is mandatory: throws if the user cancels
            let selection = try picker.requiredSingleSelection(prompt: prompt, items: items, layout: layout, newScreen: true, showSelectedItemText: true)

            print("\nYou selected: \(selection.displayName)")
            print("Description: \(selection.description)")
        } else {
            // Use when selection is optional: returns nil if the user cancels
            guard let selection = picker.singleSelection(prompt: prompt, items: items, layout: layout, newScreen: true) else {
                print("\nNo selection made")
                return
            }

            print("\nYou selected: \(selection.displayName)")
            print("Description: \(selection.description)")
        }
    }

    /// Runs a multi-selection demo.
    static func runMultiDemo(layout: PickerLayout<TestItem>, small: Bool, listOptions: DemoListOptions = DemoListOptions()) {
        let picker = makePicker(singleItemMode: listOptions.singleItemMode)
        let items = listOptions.items(from: small ? TestItem.smallList : TestItem.largeList)
        let prompt = multiPrompt

        // Empty if cancelled or nothing was chosen
        let selections = picker.multiSelection(prompt: prompt, items: items, layout: layout, newScreen: true)

        if selections.isEmpty {
            print("\nNo selections made")
        } else {
            printSelections(selections)
        }
    }

    /// Runs a multi-selection demo that edits an earlier choice.
    static func runPrecheckedDemo(layout: PickerLayout<TestItem>, small: Bool, listOptions: DemoListOptions) {
        let picker = makePicker(singleItemMode: listOptions.singleItemMode)
        let items = listOptions.items(from: small ? TestItem.smallList : TestItem.largeList)
        let saved: Set<String> = ["Swift", "JavaScript", "Rust"]

        // The picker returns nil for an empty list too, so check first to tell it from cancelling
        guard !items.isEmpty else {
            print("\nNothing to choose from")
            return
        }

        guard let selections = picker.multiSelection(prompt: multiPrompt, items: items, initiallySelected: { saved.contains($0.name) }, layout: layout) else {
            print("\nCancelled: keeping the earlier choice")
            return
        }

        if selections.isEmpty {
            print("\nEverything was unchecked")
        } else {
            printSelections(selections)
        }
    }

    static func printSelections(_ selections: [TestItem]) {
        print("\nYou selected \(selections.count) item(s):")
        selections.forEach { item in
            print(" • \(item.displayName)")
        }
    }

    /// A picker that handles one-item lists per `singleItemMode`.
    static func makePicker(singleItemMode: SingleItemSelectionMode) -> SwiftPicker {
        return SwiftPicker(interruptBehavior: .finishAsCancelled, assumeYes: false, permissionSubmitMode: .requireEnter, theme: .standard, singleItemMode: singleItemMode)
    }

    /// Runs a `.twoColumnDynamic` demo, whose right column follows the active item.
    static func runDynamicDemo(isMulti: Bool, small: Bool) throws {
        let picker = SwiftPicker()
        let items = small ? Array(TestItem.dynamicList.prefix(4)) : TestItem.dynamicList

        let prompt = """
        Choose a language to view detailed information on the right.
        This uses the dynamic detail column.
        """

        // Called each time the active item changes
        let detailForItem: (TestItem) -> String = { item in
            let notes = item.additionalNotes.map { "- \($0)" }.joined(separator: "\n")

            return """
            \(item.emoji) \(item.name)

            \(item.description)

            Additional Notes:
            \(notes)

            Last Updated:
            \(Date().formatted(date: .numeric, time: .shortened))
            """
        }

        let layout: PickerLayout<TestItem> = .twoColumnDynamic(detailForItem: detailForItem)

        if isMulti {
            let selections = picker.multiSelection(prompt: prompt, items: items, layout: layout, newScreen: true)

            if selections.isEmpty {
                print("\nNo selections made")
            } else {
                print("\nYou selected \(selections.count) item(s):")
                selections.forEach { item in
                    print(" • \(item.displayName)")
                }
            }
        } else {
            guard let selection = picker.singleSelection(prompt: prompt, items: items, layout: layout, newScreen: true) else {
                print("\nNo selection made")
                return
            }

            print("\nYou selected: \(selection.displayName)")
            print("Description: \(selection.description)")
        }
    }
}
