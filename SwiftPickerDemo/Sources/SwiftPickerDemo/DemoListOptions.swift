import ArgumentParser
import SwiftPickerKit

/// Options shared by the `single` and `multi` demos for list size and one-item handling.
struct DemoListOptions: ParsableArguments {
    @Flag(help: "List no items, to show the empty-list path")
    var empty = false

    @Flag(help: "List exactly one item, to show the one-item path")
    var one = false

    @Option(help: "How a one-item list is handled: confirm (yes/no prompt) or list")
    var singleItemMode: SingleItemSelectionMode = .confirm

    func validate() throws {
        guard !(empty && one) else {
            throw ValidationError("Pass --empty or --one, not both.")
        }
    }

    /// `list` trimmed to what `--empty` or `--one` asks for.
    func items(from list: [TestItem]) -> [TestItem] {
        return empty ? [] : (one ? Array(list.prefix(1)) : list)
    }
}

// MARK: - ExpressibleByArgument
extension SingleItemSelectionMode: @retroactive ExpressibleByArgument {
    public init?(argument: String) {
        switch argument {
        case "confirm": self = .confirm
        case "list": self = .showList
        default: return nil
        }
    }

    public var defaultValueDescription: String {
        return self == .confirm ? "confirm" : "list"
    }

    public static var allValueStrings: [String] {
        return ["confirm", "list"]
    }
}
