import ArgumentParser
import SwiftPickerKit

extension SwiftPickerDemo {
    /// Demonstrates optional and required single selection in one- and two-column layouts.
    ///
    /// Usage:
    ///     swift run SwiftPickerDemo single [--required] [--small] [--detail] [--empty | --one] [--single-item-mode confirm|list]
    ///
    /// Examples:
    ///     swift run SwiftPickerDemo single
    ///     swift run SwiftPickerDemo single --detail
    ///     swift run SwiftPickerDemo single --required --small
    ///     swift run SwiftPickerDemo single --one --single-item-mode list
    ///     swift run SwiftPickerDemo single --required --empty
    struct SingleSelection: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "single",
            abstract: "Test single-selection picker"
        )

        @Flag(name: .shortAndLong, help: "Require a selection and throw if none is made")
        var required = false

        @Flag(name: [.customShort("s"), .long], help: "Use the smaller non-scrolling list")
        var small = false

        @Flag(name: [.customShort("d"), .long], help: "Show static detail column")
        var detail = false

        @OptionGroup
        var listOptions: DemoListOptions

        func run() throws {
            let layout: PickerLayout<TestItem> =
                detail ? .twoColumnStatic(detailText: SwiftPickerDemo.staticDetailText)
                       : .singleColumn

            try SwiftPickerDemo.runSingleDemo(
                layout: layout,
                required: required,
                small: small,
                listOptions: listOptions
            )
        }
    }
}
