import AppKit
import SonjapgoDesign
import SonjapgoPalette

@MainActor
final class Demo: NSObject, NSApplicationDelegate {
    typealias Row = PaletteManagerView.Row
    private let window = NSWindow(
        contentRect: NSRect(x: 0, y: 0, width: 1040, height: 760),
        styleMask: [.titled, .closable, .miniaturizable, .resizable],
        backing: .buffered, defer: false
    )
    private let view = PaletteManagerView(frame: .zero)
    private var selection = PaletteSelection()
    private var mode = 0
    private let samples: [[Row]] = [
        [
            Row(id: "welcome", title: "처음 온 분께", subtitle: "반가워요. 어떤 일을 함께 해보고 싶으세요?", icon: "hand.wave"),
            Row(id: "thanks", title: "감사 인사", subtitle: "작은 글씨가 잘 안 보인다고 알려주셔서 고마워요.", icon: "heart"),
            Row(id: "meeting", title: "공방 모임 안내", subtitle: "토요일에 선반 만들기를 함께 연습해요.", icon: "hammer"),
            Row(id: "notice", title: "공방 준비물", subtitle: "앞치마와 연필을 챙겨 오세요.", icon: "list.bullet"),
            Row(id: "draft", title: "준비 중인 문구", subtitle: "비활성 상태의 예시입니다.", icon: "clock", isEnabled: false)
        ],
        [
            Row(id: "summarize", title: "세 줄 요약", subtitle: "핵심과 남은 일, 다음 약속을 한 줄씩 정리해요.", icon: "text.alignleft"),
            Row(id: "invite", title: "공방 초대장 쓰기", subtitle: "처음 오는 사람이 궁금해할 준비물과 일정을 적어요.", icon: "envelope")
        ],
        [
            Row(id: "palette", title: "색상 비교", subtitle: "두 가지 배경에서 선택 표시를 비교해요.", icon: "paintpalette"),
            Row(id: "review", title: "함께 검토하기", subtitle: "바뀐 화면을 처음 제안한 사람과 확인해요.", icon: "person.2")
        ]
    ]

    func applicationDidFinishLaunching(_ notification: Notification) {
        window.title = "손잡고 팔레트 · 체험용"
        window.contentMinSize = NSSize(width: 800, height: 680)
        window.isReleasedWhenClosed = false
        view.frame = window.contentLayoutRect
        view.autoresizingMask = [.width, .height]
        window.contentView = view
        DesktopGlass.install(window)
        view.usePreviewControls()
        view.onMode = { [weak self] next in
            guard let self, self.samples.indices.contains(next) else { return }
            self.mode = next
            self.reload()
        }
        view.onSearch = { [weak self] _ in self?.reload() }
        view.onSelect = { [weak self] index in
            self?.selection.select(index)
            self?.render()
        }
        view.onOpen = { [weak self] index in self?.preview(index) }
        view.onNavigate = { [weak self] _ in self?.reload() }
        view.onAction = { [weak self] key in
            guard let self else { return }
            if key == "help" {
                self.render("저장에서 공방을 검색하고 명령을 눌러 보세요. 검색어는 유지됩니다.")
            } else if key == "use", let i = self.selection.index {
                self.preview(i)
            }
        }
        reload()
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func reload() {
        selection.filter(samples[mode], query: view.searchQuery)
        render()
    }

    private func preview(_ position: Int) {
        guard let row = selection.enabledRow(at: position) else { return }
        selection.select(position)
        render("예시 · " + row.title + " — " + row.subtitle)
    }

    private func render(_ note: String? = nil) {
        let count = selection.visible.count
        let message = count == 0 ? "일치하는 항목이 없습니다. 검색어를 지우거나 모드를 바꿔 보세요." : "예시 항목 " + String(count) + "개"
        view.render(mode: mode, groups: [], groupID: nil, breadcrumb: "예시 목록",
                    rows: selection.visible.map { Optional($0) }, selected: selection.index,
                    notice: note ?? message, canGoBack: false)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

MainActor.assumeIsolated {
    let app = NSApplication.shared
    app.setActivationPolicy(.regular)
    let delegate = Demo()
    app.delegate = delegate
    withExtendedLifetime(delegate) {
        app.run()
    }
}
