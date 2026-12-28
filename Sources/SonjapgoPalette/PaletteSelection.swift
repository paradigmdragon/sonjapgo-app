import Foundation

/// Keep selection by stable ID while filtering. A missing result clears it.
public struct PaletteSelection {
    public typealias Row = PaletteManagerView.Row
    public private(set) var visible: [Row] = []
    public private(set) var selectedID: String?

    public init() {}

    public var index: Int? {
        visible.firstIndex { $0.id == selectedID }
    }

    public mutating func filter(_ rows: [Row], query: String) {
        let key = query.trimmingCharacters(in: .whitespacesAndNewlines)
        visible = Array(rows.lazy.filter {
            key.isEmpty || $0.title.localizedCaseInsensitiveContains(key)
                || $0.subtitle.localizedCaseInsensitiveContains(key)
        }.prefix(5))
        if index == nil { selectedID = visible.first?.id }
    }

    public mutating func select(_ position: Int) {
        guard visible.indices.contains(position) else { return }
        selectedID = visible[position].id
    }

    public func enabledRow(at position: Int) -> Row? {
        guard visible.indices.contains(position), visible[position].isEnabled else { return nil }
        return visible[position]
    }
}
