import XCTest
import SonjapgoPalette

final class PaletteSelectionTests: XCTestCase {
    typealias Row = PaletteManagerView.Row
    private let rows = [
        Row(id: "one", title: "감사 인사", subtitle: "고마워요"),
        Row(id: "two", title: "모임", subtitle: "공방 안내"),
        Row(id: "three", title: "공방 준비물", isEnabled: false)
    ]

    func testKoreanQueryKeepsSelectionByID() {
        var state = PaletteSelection()
        state.filter(rows, query: "")
        state.select(1)
        state.filter(rows, query: "  공방  ")
        XCTAssertEqual(state.visible.map { $0.id }, ["two", "three"])
        XCTAssertEqual(state.index, 0)
        state.filter(rows, query: "")
        XCTAssertEqual(state.index, 1)
    }

    func testNoMatchAndNewMode() {
        var state = PaletteSelection()
        state.filter(rows, query: "없는 단어")
        XCTAssertNil(state.selectedID)
        XCTAssertNil(state.index)
        state.filter(rows, query: "인사")
        XCTAssertEqual(state.selectedID, "one")
        state.filter([Row(id: "new", title: "인사")], query: "인사")
        XCTAssertEqual(state.selectedID, "new")
    }

    func testInvalidAndDisabledSlotsCannotOpen() {
        var state = PaletteSelection()
        state.filter(rows, query: "")
        state.select(-1)
        state.select(99)
        XCTAssertEqual(state.selectedID, "one")
        XCTAssertNil(state.enabledRow(at: -1))
        XCTAssertNil(state.enabledRow(at: 2))
        XCTAssertNil(state.enabledRow(at: 3))
        XCTAssertEqual(state.enabledRow(at: 1)?.id, "two")
    }

    func testLimitAppliesAfterFiltering() {
        var state = PaletteSelection()
        let list = (0..<7).map { Row(id: String($0), title: "자료 " + String($0)) }
        state.filter(list, query: " ")
        XCTAssertEqual(state.visible.count, 5)
        state.filter(list, query: "6")
        XCTAssertEqual(state.selectedID, "6")
    }
}
