import Foundation

/// Thrown when a required selection is given an empty list, so there is nothing to choose.
///
/// Thrown by `requiredSingleSelection` and by the `flagHint:` variants of `requiredSingleSelection`
/// and `requiredMultiSelection`, on every conformer, mocks included. The optional variants return
/// `nil` or an empty array instead, without drawing anything.
///
/// A separate type because adding a case to the public `SwiftPickerError` enum would break
/// downstream exhaustive `switch`es.
///
/// ```swift
/// do {
///     let branch = try picker.requiredSingleSelection(prompt: "Choose a branch", items: branches)
/// } catch let error as PickerNoItemsError {
///     // "No options available for "Choose a branch"."
///     print(error.localizedDescription)
/// }
/// ```
public struct PickerNoItemsError: Error, Equatable, LocalizedError {
    /// The prompt of the selection that had no items.
    public let prompt: String

    public init(prompt: String) {
        self.prompt = prompt
    }

    public var errorDescription: String? {
        return "No options available for \"\(prompt)\"."
    }
}
