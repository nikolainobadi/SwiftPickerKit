import Testing
@testable import SwiftPickerKit

struct SingleSelectionBehaviorTests {
    @Test
    func `Starting values empty`() {
        let (sut, state) = makeSUT()

        #expect(state.activeIndex == 0)
        #expect(state.options.count == 1)
        #expect(state.options[0].isSelected == false)

        let backspaceResult = sut.handleSpecialChar(char: .backspace, state: state)
        let spaceResult = sut.handleSpecialChar(char: .space, state: state)

        if case .continueLoop = backspaceResult {} else {
            Issue.record("Expected continueLoop on backspace")
        }
        if case .continueLoop = spaceResult {} else {
            Issue.record("Expected continueLoop on space")
        }
    }

    @Test
    func `Finishes with active item on enter`() {
        let items = [TestFactory.makeItem(name: "First"), TestFactory.makeItem(name: "Second")]
        let (sut, state) = makeSUT(items: items, activeIndex: 1)

        let result = sut.handleSpecialChar(char: .enter, state: state)

        switch result {
        case .finishSingle(let item):
            #expect(item?.displayName == items[1].displayName)
        default:
            Issue.record("Expected finishSingle with active item")
        }
    }

    @Test
    func `Finishes with nil on quit`() {
        let items = [TestFactory.makeItem(name: "QuitItem")]
        let (sut, state) = makeSUT(items: items)

        let result = sut.handleSpecialChar(char: .quit, state: state)

        switch result {
        case .finishSingle(let item):
            #expect(item == nil)
        default:
            Issue.record("Expected finishSingle(nil) on quit")
        }
    }
}

// MARK: - Empty State
extension SingleSelectionBehaviorTests {
    @Test
    func `Enter with no options continues instead of crashing`() {
        let (sut, state) = makeSUT(items: [])

        let result = sut.handleSpecialChar(char: .enter, state: state)

        if case .continueLoop = result {} else {
            Issue.record("Expected continueLoop on enter with no options")
        }
    }
}

// MARK: - SUT
private extension SingleSelectionBehaviorTests {
    func makeSUT(items: [TestItem] = [TestFactory.makeItem(name: "Item")], activeIndex: Int = 0) -> (SingleSelectionBehavior<TestItem>, SelectionState<TestItem>) {
        let options = items.map { Option(item: $0) }
        let state = SelectionState(options: options, prompt: "Prompt", isSingleSelection: true)
        state.activeIndex = activeIndex

        let sut = SingleSelectionBehavior<TestItem>()
        return (sut, state)
    }
}
