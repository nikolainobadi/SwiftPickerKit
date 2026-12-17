import Testing
@testable import SwiftPickerKit

struct TwoColumnDynamicDetailMultiBehaviorTests {
    @Test
    func `Starting values empty`() {
        let (sut, state) = makeSUT()

        #expect(state.activeIndex == 0)
        #expect(state.options.allSatisfy { $0.isSelected == false })

        let result = sut.handleSpecialChar(char: .backspace, state: state)
        if case .continueLoop = result {} else {
            Issue.record("Expected continueLoop on backspace")
        }
    }

    @Test
    func `Finishes with selected items on enter`() {
        let items = [TestFactory.makeItem(name: "First"), TestFactory.makeItem(name: "Second")]
        let (sut, state) = makeSUT(items: items, selectedIndices: [0, 1])

        let result = sut.handleSpecialChar(char: .enter, state: state)

        switch result {
        case .finishMulti(let selected):
            #expect(selected?.map { $0.displayName } == items.map { $0.displayName })
        default:
            Issue.record("Expected finishMulti on enter")
        }
    }

    @Test
    func `Toggles selection at active index on space`() {
        let items = [TestFactory.makeItem(name: "Pick")]
        let (sut, state) = makeSUT(items: items, activeIndex: 0)

        let first = sut.handleSpecialChar(char: .space, state: state)
        let firstSelection = state.options[0].isSelected
        let second = sut.handleSpecialChar(char: .space, state: state)
        let secondSelection = state.options[0].isSelected

        if case .continueLoop = first {} else {
            Issue.record("Expected continueLoop after first space")
        }
        if case .continueLoop = second {} else {
            Issue.record("Expected continueLoop after second space")
        }
        #expect(firstSelection)
        #expect(secondSelection == false)
    }

    @Test
    func `Finishes with nil on quit`() {
        let items = [TestFactory.makeItem(name: "One"), TestFactory.makeItem(name: "Two")]
        let (sut, state) = makeSUT(items: items, selectedIndices: [0, 1])

        let result = sut.handleSpecialChar(char: .quit, state: state)

        switch result {
        case .finishMulti(let selected):
            #expect(selected == nil)
        default:
            Issue.record("Expected finishMulti(nil) on quit")
        }
    }

    @Test
    func `Finishes with an empty array on enter when nothing is selected`() {
        let items = [TestFactory.makeItem(name: "One"), TestFactory.makeItem(name: "Two")]
        let (sut, state) = makeSUT(items: items)

        let result = sut.handleSpecialChar(char: .enter, state: state)

        switch result {
        case .finishMulti(let selected):
            #expect(selected?.isEmpty == true)
        default:
            Issue.record("Expected finishMulti on enter")
        }
    }
}

// MARK: - SUT
private extension TwoColumnDynamicDetailMultiBehaviorTests {
    func makeSUT(items: [TestItem] = [TestFactory.makeItem(name: "Item")], activeIndex: Int = 0, selectedIndices: Set<Int> = []) -> (TwoColumnDynamicDetailMultiBehavior<TestItem>, TwoColumnDynamicDetailState<TestItem>) {
        var options = items.map { Option(item: $0) }
        selectedIndices.forEach { index in
            if options.indices.contains(index) {
                options[index].isSelected = true
            }
        }

        let left = SelectionState(options: options, prompt: "Prompt", isSingleSelection: false)
        left.activeIndex = activeIndex
        let state = TwoColumnDynamicDetailState(leftState: left, detailForItem: { _ in "Detail" })
        let sut = TwoColumnDynamicDetailMultiBehavior<TestItem>()
        return (sut, state)
    }
}
