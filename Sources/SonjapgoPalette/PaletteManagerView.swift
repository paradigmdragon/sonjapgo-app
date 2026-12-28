import AppKit
import SonjapgoDesign

/// The palette management surface renders host-owned data only. It never reads
/// the clipboard, changes storage, activates modules, or executes a slot.
public final class PaletteManagerView: NSView, NSSearchFieldDelegate {
    public struct Row {
        public let id: String
        public let title: String
        public let subtitle: String
        public let icon: String
        public let isGroup: Bool
        public let isEnabled: Bool
        public init(id: String, title: String, subtitle: String = "", icon: String = "doc.text", isGroup: Bool = false, isEnabled: Bool = true) {
            self.id = id; self.title = title; self.subtitle = subtitle
            self.icon = icon; self.isGroup = isGroup; self.isEnabled = isEnabled
        }
    }
    public struct Group {
        public let id: String
        public let title: String
        public init(id: String, title: String) { self.id = id; self.title = title }
    }
    public var onNavigate: ((String) -> Void)?
    public var onMode: ((Int) -> Void)?
    public var onGroup: ((String) -> Void)?
    public var onSelect: ((Int) -> Void)?
    public var onOpen: ((Int) -> Void)?
    public var onAction: ((String) -> Void)?
    public var onSearch: ((String) -> Void)?
    /// Optional destination for the host's existing clipboard controls.
    public let clipboardContainer = NSView()
    public let modulesContainer = NSView()
    public let detailContainer = NSView()
    public var searchQuery: String { search.stringValue }
    public override var isFlipped: Bool { true }

    private let paper = NSView()
    public let focusContainer = NSView()
    public var focusEnabled = false { didSet {
        navigation.last?.isHidden = !focusEnabled
        if !focusEnabled && currentSection == "focus" { onNavigate?("modules") }
        needsLayout = true
    }}
    private let rail = PaletteManagerSurface()
    private let detail = PaletteManagerSurface()
    private let titleLabel = PaletteManagerView.label("손잡고 팔레트", size: 24, weight: .bold)
    private let subtitleLabel = PaletteManagerView.label("저장 · 명령 · 실행을 슬롯으로 관리하고 빠르게 사용하세요.", size: 12)
    private let search = NSSearchField()
    private let groupPicker = NSPopUpButton()
    private let breadcrumbLabel = PaletteManagerView.label("", size: 11)
    private let back = PaletteManagerActionButton()
    private let footer = PaletteManagerView.label("저장 · 명령 · 실행에서 항목을 고르면 오른쪽에 내용이 보입니다.", size: 11)
    private let noticeLabel = PaletteManagerView.label("", size: 10)
    private let detailIcon = NSImageView()
    private let detailTitle = PaletteManagerView.label("선택한 항목", size: 18, weight: .bold)
    private let detailTag = PaletteManagerView.label("", size: 11)
    private let previewBox = PaletteManagerSurface()
    private let preview = PaletteManagerView.label("항목을 선택하면 내용을 확인할 수 있습니다.", size: 12)
    private var navigation: [PaletteManagerActionButton] = []
    private var modeCards: [PaletteManagerModeCard] = []
    private var slotCards: [PaletteManagerSlotCard] = []
    private var detailActions: [PaletteManagerActionButton] = []
    private var toolbar: [PaletteManagerActionButton] = []
    private var groups: [Group] = []
    private var displayedRows: [Row?] = Array(repeating: nil, count: 5)
    private var selectedIndex: Int?
    private var currentMode = 0
    private var currentSection = "palette"
    private var isRendering = false
    private var previewOnly = false
    private let accents: [NSColor] = [
        NSColor(calibratedRed: 0.08, green: 0.34, blue: 0.97, alpha: 1),
        .systemMint,
        NSColor(calibratedRed: 0.94, green: 0.49, blue: 0.06, alpha: 1)
    ]

    public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        appearance = DesktopGlass.dark
        setAccessibilityIdentifier("palette.manager")
        rail.radius = 0; rail.tint = NSColor.white.withAlphaComponent(0.055)
        detail.radius = 22
        paper.wantsLayer = true
        paper.layer?.backgroundColor = DesktopGlass.paper.cgColor
        addSubview(paper)
        DesktopGlass.backdrop(rail, radius: 0)
        addSubview(focusContainer)
        addSubview(rail); addSubview(detail)
        let entries = [("clipboard", "클립보드", "doc.on.clipboard"), ("palette", "손잡고 팔레트", "square.3.layers.3d"), ("modules", "모듈", "cube"), ("documents", "문서", "doc.text"), ("settings", "설정", "slider.horizontal.3"), ("more", "도움말", "questionmark.circle"), ("focus", "지금 할 일", "checklist")]
        for (key, title, symbol) in entries {
            let button = actionButton(title, icon: symbol) { [weak self] in self?.onNavigate?(key) }
            button.title = ""; button.imagePosition = .imageOnly; button.alignment = .center
            button.symbolConfiguration = .init(pointSize: 21, weight: .regular)
            button.toolTip = title; button.setAccessibilityLabel(title); button.isNavigation = true
            button.isSelected = key == "palette"
            button.isHidden = key == "focus"
            button.setAccessibilityIdentifier("palette.navigation.\(key)")
            rail.addSubview(button); navigation.append(button)
        }
        let local = Self.label("로컬 도구", size: 11)
        local.textColor = .secondaryLabelColor
        local.identifier = NSUserInterfaceItemIdentifier("palette.localLabel")
        local.isHidden = true; rail.addSubview(local)
        addSubview(titleLabel); addSubview(subtitleLabel)
        subtitleLabel.textColor = .labelColor
        search.placeholderString = "슬롯 검색"; search.delegate = self
        search.controlSize = .regular
        search.setAccessibilityLabel("슬롯 검색")
        search.setAccessibilityIdentifier("palette.search")
        addSubview(search)
        let names = ["저장", "명령", "실행"]
        let icons = ["doc.on.clipboard", "terminal", "bolt"]
        let descriptions = ["문구 · 프롬프트 · 자료", "명령어 · 변수 · 자동화", "기능 · 스킬 · 모듈"]
        for i in 0..<3 {
            let card = PaletteManagerModeCard(title: names[i], subtitle: descriptions[i], symbol: icons[i], accent: accents[i])
            card.onClick = { [weak self] in self?.onMode?(i) }
            card.setAccessibilityIdentifier("palette.mode.\(i)")
            addSubview(card); modeCards.append(card)
        }
        back.title = ""; back.image = NSImage(systemSymbolName: "chevron.left", accessibilityDescription: "이전 그룹")
        back.toolTip = "이전 그룹"; back.onClick = { [weak self] in self?.onAction?("back") }
        back.setAccessibilityIdentifier("palette.group.back")
        addSubview(back); addSubview(breadcrumbLabel)
        groupPicker.target = self; groupPicker.action = #selector(groupChanged)
        groupPicker.setAccessibilityIdentifier("palette.group.picker")
        addSubview(groupPicker)
        for i in 0..<5 {
            let slot = PaletteManagerSlotCard(index: i)
            slot.onSelect = { [weak self] in self?.onSelect?(i) }
            slot.onOpen = { [weak self] in self?.onOpen?(i) }
            slot.setAccessibilityIdentifier("palette.slot.\(i + 1)")
            addSubview(slot); slotCards.append(slot)
        }
        for (title, icon, key) in [("항목 추가", "plus", "addText"), ("그룹 추가", "folder.badge.plus", "addGroup"), ("위로", "arrow.up", "moveUp"), ("아래로", "arrow.down", "moveDown")] {
            let button = actionButton(title, icon: icon) { [weak self] in self?.onAction?(key) }
            button.font = .systemFont(ofSize: 10, weight: .medium)
            button.setAccessibilityIdentifier("palette.action.\(key)")
            addSubview(button); toolbar.append(button)
        }
        detailIcon.imageScaling = .scaleProportionallyDown
        detail.addSubview(detailIcon); detail.addSubview(detailTitle); detail.addSubview(detailTag)
        detailTag.textColor = .secondaryLabelColor
        previewBox.radius = 14; previewBox.tint = NSColor.white.withAlphaComponent(0.08)
        detail.addSubview(previewBox); previewBox.addSubview(preview)
        preview.maximumNumberOfLines = 6
        for (title, icon, key) in [("바로 사용하기", "play.fill", "use"), ("편집", "pencil", "edit"), ("복제", "doc.on.doc", "duplicate"), ("위치 변경", "arrow.up.arrow.down", "move"), ("배치 삭제", "trash", "delete")] {
            let button = actionButton(title, icon: icon) { [weak self] in self?.onAction?(key) }
            button.setAccessibilityIdentifier("palette.action.\(key)")
            detail.addSubview(button); detailActions.append(button)
        }
        detailActions[0].isSelected = true
        footer.textColor = .secondaryLabelColor
        addSubview(footer); addSubview(noticeLabel)
        noticeLabel.textColor = .secondaryLabelColor
        let help = actionButton("사용 방법", icon: "questionmark.circle") { [weak self] in self?.onAction?("help") }
        help.identifier = NSUserInterfaceItemIdentifier("palette.help")
        addSubview(help)
        clipboardContainer.setAccessibilityIdentifier("palette.clipboard.container")
        addSubview(clipboardContainer)
        addSubview(modulesContainer)
        addSubview(detailContainer)
        render(mode: 0, groups: [], groupID: nil, breadcrumb: "", rows: [], selected: nil, notice: "")
        showSection("palette")
    }
    public required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    /// Restrict the view to reading sample rows. This does not grant any host capability.
    public func usePreviewControls() {
        showSection("palette")
        previewOnly = true
        for button in navigation { button.isHidden = !button.isSelected }
        for button in toolbar { button.isHidden = true }
        for button in detailActions.dropFirst() { button.isHidden = true }
        groupPicker.isHidden = true
        back.isHidden = true
        subtitleLabel.stringValue = "모드와 항목을 골라 보세요. 모든 내용은 예시입니다."
        footer.stringValue = "검색은 현재 모드에서 작동합니다. 사용 예시는 화면에만 표시됩니다."
    }

    /// Both destinations share this window and the same navigation rail.
    public func showSection(_ section: String) {
        guard ["palette", "clipboard", "modules", "documents", "settings", "more", "focus"].contains(section) else { return }
        currentSection = section
        for child in subviews where child !== paper && child !== focusContainer && child !== rail && child !== clipboardContainer && child !== modulesContainer && child !== detailContainer { child.isHidden = section != "palette" }
        focusContainer.isHidden = section != "focus"
        clipboardContainer.isHidden = section != "clipboard"
        modulesContainer.isHidden = section != "modules"
        detailContainer.isHidden = !["documents", "settings", "more"].contains(section)
        for (index, button) in navigation.enumerated() { button.isSelected = index == (["clipboard", "palette", "modules", "documents", "settings", "more", "focus"].firstIndex(of: section) ?? 1) }
        needsLayout = true
    }

    /// Missing positions are empty slots; incoming data is never expanded or seeded.
    public func render(mode: Int, groups: [Group], groupID: String?, breadcrumb: String, rows: [Row?], selected: Int?, notice: String, canGoBack: Bool? = nil) {
        isRendering = true; defer { isRendering = false }
        currentMode = min(2, max(0, mode)); self.groups = groups
        displayedRows = (0..<5).map { rows.indices.contains($0) ? rows[$0] : nil }
        selectedIndex = selected.flatMap { (0..<5).contains($0) ? $0 : nil }
        modeCards.enumerated().forEach { $0.element.isSelected = $0.offset == currentMode }
        let oldGroup = groupPicker.selectedItem?.representedObject as? String
        if groupPicker.itemArray.compactMap({ $0.representedObject as? String }) != groups.map(\.id) || Array(groupPicker.itemTitles.prefix(groups.count)) != groups.map(\.title) {
            groupPicker.removeAllItems()
            for group in groups { groupPicker.addItem(withTitle: group.title); groupPicker.lastItem?.representedObject = group.id }
            if !groups.isEmpty { groupPicker.menu?.addItem(.separator()); groupPicker.addItem(withTitle: "현재 그룹 이름 변경…") }
        }
        if let wanted = groupID ?? oldGroup, let index = groups.firstIndex(where: { $0.id == wanted }) { groupPicker.selectItem(at: index) }
        groupPicker.isEnabled = !groups.isEmpty
        breadcrumbLabel.stringValue = breadcrumb.isEmpty ? "슬롯 1–5" : breadcrumb
        breadcrumbLabel.toolTip = breadcrumb
        back.isEnabled = canGoBack ?? !breadcrumb.isEmpty
        for i in 0..<5 { slotCards[i].render(displayedRows[i], selected: selectedIndex == i, accent: accents[currentMode], previewOnly: previewOnly) }
        let chosen = selectedIndex.flatMap { displayedRows[$0] }
        detailIcon.image = NSImage(systemSymbolName: chosen?.icon ?? "square.3.layers.3d", accessibilityDescription: nil)
        detailIcon.contentTintColor = accents[currentMode]
        detailTitle.stringValue = chosen?.title ?? "선택한 항목"
        detailTitle.maximumNumberOfLines = 2
        detailTag.stringValue = chosen.map { "\(["저장", "명령", "실행"][currentMode]) · \($0.isGroup ? "그룹" : "슬롯 \((selectedIndex ?? 0) + 1)")" } ?? ""
        preview.stringValue = chosen.map { $0.subtitle.isEmpty ? ($0.isGroup ? "그룹 열기를 눌러 안으로 들어갈 수 있습니다." : "이 항목을 바로 사용할 수 있습니다.") : $0.subtitle } ?? "항목을 선택하면 내용을 확인할 수 있습니다."
        for button in detailActions { button.isEnabled = chosen != nil }
        detailActions[0].isEnabled = chosen?.isEnabled == true
        detailActions[0].title = previewOnly
            ? "사용 예시 보기" : (chosen?.isGroup == true ? "그룹 열기" : "바로 사용하기")
        toolbar[2].isEnabled = chosen != nil && (selectedIndex ?? 0) > 0
        toolbar[3].isEnabled = chosen != nil && (selectedIndex ?? 4) < 4
        noticeLabel.stringValue = notice
        needsLayout = true
    }
    public func controlTextDidChange(_ obj: Notification) {
        guard !isRendering else { return }
        onSearch?(search.stringValue)
    }
    @objc private func groupChanged() {
        guard !isRendering else { return }
        if let id = groupPicker.selectedItem?.representedObject as? String { onGroup?(id) }
        else { onAction?("renameGroup") }
    }
    public override func layout() {
        super.layout()
        let width = bounds.width, height = bounds.height - 32
        let wide = width >= 880
        let railWidth: CGFloat = wide ? min(216, width * 0.20) : 64
        let mainX = railWidth + 20, gap: CGFloat = 12, detailWidth: CGFloat = width < 960 ? 190 : 222
        paper.frame = NSRect(x: railWidth, y: 0, width: width - railWidth, height: bounds.height)
        focusContainer.frame = NSRect(x: railWidth + 12, y: 12, width: width - railWidth - 24, height: bounds.height - 24)
        let detailX = width - detailWidth - 22, centerWidth = detailX - mainX - gap
        rail.frame = NSRect(x: 0, y: 0, width: railWidth, height: bounds.height)
        detailContainer.frame = NSRect(x: railWidth + 1, y: 0, width: width - railWidth - 1, height: height)
        modulesContainer.frame = NSRect(x: railWidth + 1, y: 0, width: width - railWidth - 1, height: height)
        clipboardContainer.frame = NSRect(x: railWidth + 1, y: 0, width: width - railWidth - 1, height: height)
        for (index, button) in navigation.enumerated() {
            let y: CGFloat = index == 6 ? 48 : index < 3 ? (focusEnabled ? 99 : 48) + CGFloat(index)*51 : bounds.height - CGFloat(6-index)*50 - 16
            let text = wide ? "  " + (button.toolTip ?? "") : ""
            if button.title != text {
                button.title = text
                button.alignment = wide ? .left : .center
                button.imagePosition = wide ? .imageLeading : .imageOnly
                button.symbolConfiguration = .init(pointSize: 17, weight: .medium)
                button.font = .systemFont(ofSize: 15, weight: .medium)
            }
            button.frame = NSRect(x: 10, y: y, width: railWidth-20, height: 42)
        }
        titleLabel.frame = NSRect(x: mainX, y: 25, width: centerWidth, height: 32)
        subtitleLabel.frame = NSRect(x: mainX, y: 61, width: centerWidth, height: 22)
        search.frame = NSRect(x: detailX, y: 32, width: detailWidth, height: 28)
        let cardWidth = (centerWidth - 16) / 3
        for (index, card) in modeCards.enumerated() { card.frame = NSRect(x: mainX + CGFloat(index) * (cardWidth + 8), y: 102, width: cardWidth, height: 108) }
        back.frame = NSRect(x: mainX, y: 225, width: 28, height: 28)
        breadcrumbLabel.frame = NSRect(x: mainX + 34, y: 230, width: max(60, centerWidth - 214), height: 20)
        groupPicker.frame = NSRect(x: mainX + centerWidth - 170, y: 225, width: 170, height: 28)
        let rowHeight = min(57, (height - 405) / 5)
        for (index, slot) in slotCards.enumerated() { slot.frame = NSRect(x: mainX, y: 269 + CGFloat(index) * (rowHeight + 7), width: centerWidth, height: rowHeight) }
        let toolbarY = 269 + 5 * (rowHeight + 7) + 3
        var toolbarX = mainX
        for (index, button) in toolbar.enumerated() {
            let buttonWidth: CGFloat = index < 2 ? 105 : 65
            button.frame = NSRect(x: toolbarX, y: toolbarY, width: buttonWidth, height: 27); toolbarX += buttonWidth + 7
        }
        detail.frame = NSRect(x: detailX, y: 102, width: detailWidth, height: height - 156)
        detailIcon.frame = NSRect(x: 18, y: 18, width: 46, height: 46)
        detailTitle.frame = NSRect(x: 18, y: 78, width: detailWidth - 36, height: 47)
        detailTag.frame = NSRect(x: 18, y: 131, width: detailWidth - 36, height: 18)
        previewBox.frame = NSRect(x: 16, y: 160, width: detailWidth - 32, height: 102)
        preview.frame = NSRect(x: 12, y: 12, width: detailWidth - 56, height: 78)
        let actionHeight = min(37, (detail.bounds.height - 320) / 5)
        for (index, button) in detailActions.enumerated() { button.frame = NSRect(x: 16, y: 280 + CGFloat(index) * (actionHeight + 7), width: detailWidth - 32, height: actionHeight) }
        footer.frame = NSRect(x: mainX, y: height - 39, width: width - mainX - 160, height: 22)
        noticeLabel.frame = NSRect(x: mainX, y: height - 61, width: width - mainX - 32, height: 18)
        subviews.first { $0.identifier?.rawValue == "palette.help" }?.frame = NSRect(x: width - 135, y: height - 43, width: 110, height: 28)
        for child in subviews where child !== rail && child !== paper && child !== focusContainer { child.frame.origin.y += 32 }
    }
    public override func draw(_ dirtyRect: NSRect) {

        guard currentSection == "palette" else { return }
        NSColor.white.withAlphaComponent(0.23).setStroke()
        let path = NSBezierPath(); path.move(to: NSPoint(x: 196, y: bounds.height - 53)); path.line(to: NSPoint(x: bounds.width - 24, y: bounds.height - 53)); path.stroke()
    }
    private static func label(_ text: String, size: CGFloat, weight: NSFont.Weight = .regular) -> NSTextField {
        let field = NSTextField(labelWithString: text)
        field.font = .systemFont(ofSize: size, weight: weight); field.lineBreakMode = .byTruncatingTail
        field.textColor = .labelColor
        return field
    }
    private func actionButton(_ title: String, icon: String, action: @escaping () -> Void) -> PaletteManagerActionButton {
        let button = PaletteManagerActionButton()
        button.title = title; button.image = NSImage(systemSymbolName: icon, accessibilityDescription: nil)
        button.imagePosition = .imageLeading; button.alignment = .left; button.font = .systemFont(ofSize: 13, weight: .semibold)
        button.onClick = action
        return button
    }
}

private final class PaletteManagerSurface: NSView {
    var tint = NSColor.white.withAlphaComponent(0.08) { didSet { updateSurface() } }
    var radius: CGFloat = 16 { didSet { updateSurface() } }
    override var isFlipped: Bool { true }
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect); wantsLayer = true
        updateSurface()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    private func updateSurface() {
        layer?.backgroundColor = tint.cgColor; layer?.cornerRadius = radius
        layer?.borderColor = NSColor.white.withAlphaComponent(0.23).cgColor; layer?.borderWidth = 1
        layer?.masksToBounds = true
    }
}

private final class PaletteManagerButtonCell: NSButtonCell {
    override func drawInterior(withFrame cellFrame: NSRect, in controlView: NSView) {
        // Keep native text/icon drawing inside the rounded action surface.
        let padding: CGFloat = cellFrame.width >= 100 ? 14 : 4
        super.drawInterior(withFrame: title.isEmpty ? cellFrame : cellFrame.insetBy(dx: padding, dy: 0), in: controlView)
    }
}

private final class PaletteManagerActionButton: NSButton {
    var onClick: (() -> Void)?
    var isNavigation = false { didSet { updateAppearance() } }
    var isSelected = false { didSet { updateAppearance() } }
    override var isEnabled: Bool { didSet { alphaValue = isEnabled ? 1 : 0.45 } }
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        cell = PaletteManagerButtonCell(textCell: "")
        isBordered = false; bezelStyle = .regularSquare; imageScaling = .scaleProportionallyDown
        wantsLayer = true; target = self; action = #selector(performAction)
        updateAppearance()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    @objc private func performAction() { if isEnabled { onClick?() } }
    private func updateAppearance() {
        layer?.cornerRadius = 11; layer?.borderWidth = isNavigation ? 0 : 1
        layer?.backgroundColor = (isSelected ? NSColor.systemMint.withAlphaComponent(0.12) : (isNavigation ? NSColor.clear : NSColor.white.withAlphaComponent(0.08))).cgColor
        layer?.borderColor = NSColor.white.withAlphaComponent(0.23).cgColor
        contentTintColor = isSelected ? .systemMint : .labelColor
    }
}

private final class PaletteManagerModeCard: NSView {
    var onClick: (() -> Void)?
    var isSelected = false { didSet { updateAppearance() } }
    private let accent: NSColor
    private let icon = NSImageView()
    private let titleLabel: NSTextField
    private let subtitleLabel: NSTextField
    override var isFlipped: Bool { true }
    init(title: String, subtitle: String, symbol: String, accent: NSColor) {
        self.accent = accent
        titleLabel = NSTextField(labelWithString: title); subtitleLabel = NSTextField(labelWithString: subtitle)
        super.init(frame: .zero); wantsLayer = true
        setAccessibilityRole(.button); setAccessibilityLabel(title)
        icon.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil); icon.contentTintColor = accent
        icon.imageScaling = .scaleProportionallyDown
        titleLabel.alignment = .center; titleLabel.font = .systemFont(ofSize: 18, weight: .bold)
        subtitleLabel.alignment = .center; subtitleLabel.font = .systemFont(ofSize: 10)
        subtitleLabel.textColor = .secondaryLabelColor; subtitleLabel.lineBreakMode = .byTruncatingTail
        [icon, titleLabel, subtitleLabel].forEach { addSubview($0) }; updateAppearance()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    override func layout() {
        super.layout()
        icon.frame = NSRect(x: bounds.midX - 15, y: 13, width: 30, height: 30)
        titleLabel.frame = NSRect(x: 8, y: 52, width: bounds.width - 16, height: 24)
        subtitleLabel.frame = NSRect(x: 6, y: 83, width: bounds.width - 12, height: 17)
    }
    override func mouseDown(with event: NSEvent) { onClick?() }
    override func hitTest(_ point: NSPoint) -> NSView? { super.hitTest(point) == nil ? nil : self }
    override func accessibilityPerformPress() -> Bool { onClick?(); return true }
    private func updateAppearance() {
        layer?.cornerRadius = 18; layer?.borderWidth = isSelected ? 1.5 : 1
        layer?.borderColor = (isSelected ? accent.withAlphaComponent(0.55) : NSColor.white.withAlphaComponent(0.23)).cgColor
        layer?.backgroundColor = accent.withAlphaComponent(isSelected ? 0.12 : 0.045).cgColor
        setAccessibilityValue(isSelected ? "선택됨" : "")
    }
}

private final class PaletteManagerSlotCard: NSView {
    var onSelect: (() -> Void)?
    var onOpen: (() -> Void)?
    private let number: NSTextField
    private let icon = NSImageView()
    private let titleLabel = NSTextField(labelWithString: "")
    private let subtitleLabel = NSTextField(labelWithString: "")
    private let open = PaletteManagerActionButton()
    private var canOpen = true
    override var isFlipped: Bool { true }
    init(index: Int) {
        number = NSTextField(labelWithString: String(index + 1))
        super.init(frame: .zero); wantsLayer = true
        setAccessibilityRole(.button)
        number.font = .systemFont(ofSize: 19, weight: .semibold); number.alignment = .center
        number.wantsLayer = true; number.layer?.cornerRadius = 11
        icon.imageScaling = .scaleProportionallyDown
        titleLabel.font = .systemFont(ofSize: 13, weight: .semibold); titleLabel.lineBreakMode = .byTruncatingTail
        subtitleLabel.font = .systemFont(ofSize: 10); subtitleLabel.textColor = .secondaryLabelColor
        subtitleLabel.lineBreakMode = .byTruncatingTail
        open.onClick = { [weak self] in self?.onOpen?() }
        [number, icon, titleLabel, subtitleLabel, open].forEach { addSubview($0) }
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    func render(_ row: PaletteManagerView.Row?, selected: Bool, accent: NSColor, previewOnly: Bool) {
        titleLabel.stringValue = row?.title ?? "빈 슬롯"
        subtitleLabel.stringValue = row?.subtitle ?? "새 항목을 추가할 수 있어요."
        icon.image = NSImage(systemSymbolName: row?.icon ?? "sparkles", accessibilityDescription: nil)
        icon.contentTintColor = accent; number.textColor = accent
        number.layer?.backgroundColor = accent.withAlphaComponent(0.09).cgColor
        open.image = NSImage(systemSymbolName: row.map { $0.isGroup ? "chevron.right" : "play.fill" } ?? "plus", accessibilityDescription: row == nil ? "항목 추가" : "사용")
        open.isEnabled = row?.isEnabled ?? true
        if previewOnly {
            open.isHidden = row == nil
            open.setAccessibilityLabel("사용 예시 보기")
            if row == nil { subtitleLabel.stringValue = "" }
        }
        canOpen = previewOnly ? row?.isEnabled == true : (row?.isEnabled ?? true)
        open.contentTintColor = accent
        layer?.cornerRadius = 15; layer?.borderWidth = selected ? 1.2 : 1
        layer?.borderColor = (selected ? accent.withAlphaComponent(0.42) : NSColor.white.withAlphaComponent(0.23)).cgColor
        layer?.backgroundColor = (selected ? accent.withAlphaComponent(0.10) : NSColor.white.withAlphaComponent(0.08)).cgColor
        setAccessibilityLabel("\(number.stringValue) \(titleLabel.stringValue)")
        setAccessibilityValue(selected ? "선택됨" : "")
    }
    override func layout() {
        super.layout()
        number.frame = NSRect(x: 10, y: bounds.midY - 18, width: 35, height: 36)
        icon.frame = NSRect(x: 56, y: bounds.midY - 15, width: 30, height: 30)
        titleLabel.frame = NSRect(x: 98, y: 10, width: max(20, bounds.width - 158), height: 20)
        subtitleLabel.frame = NSRect(x: 98, y: 28, width: max(20, bounds.width - 158), height: 16)
        open.frame = NSRect(x: bounds.width - 45, y: bounds.midY - 16, width: 32, height: 32)
    }
    override func hitTest(_ point: NSPoint) -> NSView? {
        guard let hit = super.hitTest(point) else { return nil }
        return hit === open ? open : self
    }
    override func mouseDown(with event: NSEvent) {
        if event.clickCount > 1 { if canOpen { onOpen?() } }
        else { onSelect?() }
    }
    override func accessibilityPerformPress() -> Bool { onSelect?(); return true }
}
