import AppKit

/// The glass is a sibling behind the controls so moving an embedded view
/// between the manager and a standalone window preserves its responders.
public enum DesktopGlass {
    public static let density = 0.63
    public static let paper = NSColor(srgbRed: 0.087, green: 0.123, blue: 0.129, alpha: 1)
    public static func blur(_ frame: NSRect, radius: CGFloat = 0) -> NSVisualEffectView {
        let v = NSVisualEffectView(frame: frame)
        v.blendingMode = .behindWindow
        v.material = .sidebar
        v.appearance = dark
        v.state = .active
        v.wantsLayer = true
        v.layer?.cornerRadius = radius
        v.layer?.masksToBounds = true
        v.autoresizingMask = [.width, .height]
        return v
    }
    public static let dark = NSAppearance(named: .darkAqua)
    public static let emerald = NSColor(srgbRed: 0.028, green: 0.087, blue: 0.076, alpha: 1)

    public static func prepare(_ window: NSWindow) {
        window.isOpaque = false
        window.backgroundColor = .clear
        window.titlebarAppearsTransparent = true
        window.appearance = dark
    }

    public static func install(_ window: NSWindow) {
        prepare(window)
        if let root = window.contentView {
            root.wantsLayer = true
            root.layer?.backgroundColor = paper.cgColor
        }
    }

    public static func backdrop(_ root: NSView, radius: CGFloat = 18) {
        root.appearance = dark
        let surface = blur(root.bounds, radius: radius)
        let film = GlassFilm(frame: surface.bounds)
        film.autoresizingMask = [.width, .height]
        film.radius = radius
        surface.addSubview(film)
        root.addSubview(surface, positioned: .below, relativeTo: nil)
    }

    public static func surface(_ frame: NSRect, content: NSView, radius: CGFloat) -> NSView {
        let surface: NSView
        if #available(macOS 26.0, *) {
            let glass = NSGlassEffectView(frame: frame)
            glass.style = .regular
            glass.cornerRadius = radius
            glass.contentView = content
            surface = glass
        } else {
            let blur = NSVisualEffectView(frame: frame)
            blur.blendingMode = .behindWindow
            blur.state = .active
            blur.material = .hudWindow
            content.frame = blur.bounds
            content.autoresizingMask = [.width, .height]
            blur.addSubview(content)
            surface = blur
        }
        surface.appearance = dark
        let film = GlassFilm(frame: content.bounds)
        film.autoresizingMask = [.width, .height]
        film.radius = radius
        content.addSubview(film, positioned: .below, relativeTo: nil)
        return surface
    }

    public static func inset(_ view: NSView) {
        view.wantsLayer = true
        view.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.055).cgColor
        view.layer?.borderColor = NSColor.white.withAlphaComponent(0.16).cgColor
        view.layer?.borderWidth = 0.75
    }
}

private final class GlassFilm: NSView {
    var radius: CGFloat = 18
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
    override func draw(_ dirtyRect: NSRect) {
        let shape = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: radius, yRadius: radius)
        let strong = NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency
        DesktopGlass.emerald.withAlphaComponent(strong ? 1 : DesktopGlass.density).setFill()
        shape.fill()
        NSGradient(colors: [.white.withAlphaComponent(0.13), .clear, .black.withAlphaComponent(0.08)])?.draw(in: shape, angle: -50)
        NSColor.white.withAlphaComponent(0.4).setStroke()
        shape.lineWidth = 1
        shape.stroke()
    }
}
