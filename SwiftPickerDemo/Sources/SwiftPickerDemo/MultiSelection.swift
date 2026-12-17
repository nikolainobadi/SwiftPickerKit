import ArgumentParser
import SwiftPickerKit

extension SwiftPickerDemo {
    /// Demonstrates multi-selection: Space toggles an item, Enter confirms, and the result is
    /// empty if cancelled. `--prechecked` starts with a few items checked and reports cancelling
    /// separately from unchecking everything.
    ///
    /// Usage:
    ///     swift run SwiftPickerDemo multi [--small] [--detail] [--prechecked] [--empty | --one] [--single-item-mode confirm|list]
    ///
    /// Examples:
    ///     swift run SwiftPickerDemo multi
    ///     swift run SwiftPickerDemo multi --detail
    ///     swift run SwiftPickerDemo multi --prechecked
    ///     swift run SwiftPickerDemo multi --one
    struct MultiSelection: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "multi",
            abstract: "Test multi-selection picker"
        )

        @Flag(name: [.customShort("s"), .long], help: "Use the smaller non-scrolling list")
        var small = false

        @Flag(name: [.customShort("d"), .long], help: "Show static detail column")
        var detail = false

        @Flag(name: [.customShort("p"), .long], help: "Start with a few items checked; always lists, ignoring --single-item-mode")
        var prechecked = false

        @OptionGroup
        var listOptions: DemoListOptions

        func run() throws {
            let layout: PickerLayout<TestItem> =
                detail ? .twoColumnStatic(detailText: SwiftPickerDemo.staticDetailText)
                       : .singleColumn

            if prechecked {
                SwiftPickerDemo.runPrecheckedDemo(layout: layout, small: small, listOptions: listOptions)
            } else {
                SwiftPickerDemo.runMultiDemo(layout: layout, small: small, listOptions: listOptions)
            }
        }
    }
}
