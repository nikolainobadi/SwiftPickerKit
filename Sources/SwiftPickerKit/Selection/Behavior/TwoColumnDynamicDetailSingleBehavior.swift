struct TwoColumnDynamicDetailSingleBehavior<Item: DisplayablePickerItem>: SelectionBehavior {

    func handleSpecialChar(char: SpecialChar, state: TwoColumnDynamicDetailState<Item>) -> SelectionOutcome<Item> {
        switch char {
        case .enter:
            guard let item = state.activeItem else {
                return .continueLoop
            }

            return .finishSingle(item)
        case .quit:
            return .finishSingle(nil)
        case .space, .backspace:
            return .continueLoop
        }
    }
}
