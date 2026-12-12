import ArgumentParser
import SwiftPickerKit

extension SwiftPickerDemo {
    /// Demonstrates `.twoColumnDynamic`, whose right column is built by a closure for the
    /// active item.
    ///
    /// Usage:
    ///     swift run SwiftPickerDemo dynamic [--small] [--multi]
    ///
    /// Examples:
    ///     swift run SwiftPickerDemo dynamic
    ///     swift run SwiftPickerDemo dynamic --multi
    struct DynamicDetail: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "dynamic",
            abstract: "Test dynamic two-column detail picker"
        )

        @Flag(name: [.customShort("s"), .long], help: "Use the smaller list")
        var small = false

        @Flag(name: [.customShort("m"), .long], help: "Use multi-selection mode")
        var multi = false

        func run() throws {
            try SwiftPickerDemo.runDynamicDemo(
                isMulti: multi,
                small: small
            )
        }
    }
}
