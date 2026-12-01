// CuePane — a teleprompter that hides itself from screen recordings.
//
// Build:   make build
// Run:     ./CuePane               (reads ~/Documents/prompter.txt)
//          ./CuePane myscript.txt
//
// Keys:    space play/pause · ↑↓ speed · +/- text size · J/K jump section
//          R back to top · [ ] narrower/wider · , . shorter/taller
//          D dim/brighten · O open file · Q quit
//
// The window floats above other windows and can be dragged.
// Capture exclusion is requested but depends on macOS and recorder API.

import Cocoa

// MARK: - Panel that can take keys while borderless

final class KeyPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

// MARK: - Content

final class PrompterView: NSView {
    let scrollView = NSScrollView()
    let textView = NSTextView()

    var speed: CGFloat = 40          // pixels per second
    var fontSize: CGFloat = 32
    var playing = false
    var breakPoints: [CGFloat] = []

    private var timer: Timer?
    private var lastTick: CFTimeInterval = 0

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true

        scrollView.frame = bounds
        scrollView.autoresizingMask = [.width, .height]
        scrollView.hasVerticalScroller = false
        scrollView.drawsBackground = false
        scrollView.scrollerStyle = .overlay

        let size = scrollView.contentSize

        textView.frame = NSRect(origin: .zero, size: size)
        textView.isEditable = false
        textView.isSelectable = false
        textView.drawsBackground = false
        textView.textColor = .white
        textView.textContainerInset = NSSize(width: 34, height: 40)
        textView.minSize = NSSize(width: 0, height: 0)
        textView.maxSize = NSSize(width: size.width, height: .greatestFiniteMagnitude)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainer?.containerSize =
            NSSize(width: size.width - 68, height: .greatestFiniteMagnitude)
        textView.textContainer?.widthTracksTextView = true

        scrollView.documentView = textView
        addSubview(scrollView)

        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    required init?(coder: NSCoder) { fatalError() }

    // keep the text column in step with the window when it is resized
    override func resizeSubviews(withOldSize old: NSSize) {
        super.resizeSubviews(withOldSize: old)
        let w = scrollView.contentSize.width
        textView.maxSize = NSSize(width: w, height: .greatestFiniteMagnitude)
        textView.textContainer?.containerSize =
            NSSize(width: w - 68, height: .greatestFiniteMagnitude)
        textView.setFrameSize(NSSize(width: w, height: textView.frame.height))
    }

    // MARK: text

    func load(_ raw: String) {
        let body = NSMutableAttributedString()
        let para = NSMutableParagraphStyle()
        para.lineSpacing = fontSize * 0.42
        para.paragraphSpacing = fontSize * 0.75

        let cueColor = NSColor(calibratedRed: 0.39, green: 0.70, blue: 1.0, alpha: 1)
        let brkColor = NSColor(calibratedRed: 0.22, green: 0.84, blue: 0.48, alpha: 1)

        for block in raw.replacingOccurrences(of: "\r", with: "")
                        .components(separatedBy: "\n\n") {
            let t = block.trimmingCharacters(in: .whitespacesAndNewlines)
            if t.isEmpty { continue }

            let isBreak = t.allSatisfy { $0 == "." } && t.count >= 3
            let isCue = t.hasPrefix("[") && t.hasSuffix("]")

            let text = isBreak ? "•  •  •" : t
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: isBreak ? fontSize * 0.5
                                                : (isCue ? fontSize * 0.55 : fontSize),
                                         weight: isCue || isBreak ? .semibold : .medium),
                .foregroundColor: isBreak ? brkColor : (isCue ? cueColor : NSColor.white),
                .paragraphStyle: para
            ]
            body.append(NSAttributedString(string: text + "\n\n", attributes: attrs))
        }

        textView.textStorage?.setAttributedString(body)
        if let tc = textView.textContainer, let lm = textView.layoutManager {
            lm.ensureLayout(for: tc)
            let used = lm.usedRect(for: tc).size
            textView.setFrameSize(NSSize(width: textView.frame.width,
                                         height: used.height + 120))
        }
        indexBreaks(raw)
        scrollTo(0)
    }

    private func indexBreaks(_ raw: String) {
        breakPoints = []
        guard let lm = textView.layoutManager, let tc = textView.textContainer else { return }
        let s = textView.string as NSString
        var searchFrom = 0
        while searchFrom < s.length {
            let r = s.range(of: "•  •  •", range: NSRange(location: searchFrom, length: s.length - searchFrom))
            if r.location == NSNotFound { break }
            let glyphs = lm.glyphRange(forCharacterRange: r, actualCharacterRange: nil)
            let rect = lm.boundingRect(forGlyphRange: glyphs, in: tc)
            breakPoints.append(rect.origin.y - bounds.height * 0.3)
            searchFrom = r.location + r.length
        }
    }

    // MARK: scrolling

    private func tick() {
        guard playing else { lastTick = 0; return }
        let now = CACurrentMediaTime()
        if lastTick == 0 { lastTick = now; return }
        let dy = speed * CGFloat(now - lastTick)
        lastTick = now
        scrollTo(scrollView.contentView.bounds.origin.y + dy)
    }

    func scrollTo(_ y: CGFloat) {
        let maxY = max(0, (textView.frame.height) - scrollView.contentView.bounds.height + 200)
        let clamped = min(max(0, y), maxY)
        scrollView.contentView.scroll(to: NSPoint(x: 0, y: clamped))
        scrollView.reflectScrolledClipView(scrollView.contentView)
        if clamped >= maxY { playing = false }
    }

    func jump(_ dir: Int) {
        let cur = scrollView.contentView.bounds.origin.y
        let target: CGFloat?
        if dir > 0 { target = breakPoints.first { $0 > cur + 10 } }
        else { target = breakPoints.reversed().first { $0 < cur - 10 } }
        scrollTo(target ?? (dir > 0 ? .greatestFiniteMagnitude : 0))
    }

    var rawText: String = "" { didSet { load(rawText) } }
}

// MARK: - App

final class AppDelegate: NSObject, NSApplicationDelegate {
    var panel: KeyPanel!
    var view: PrompterView!
    var dim: CGFloat = 0.88

    func applicationDidFinishLaunching(_ n: Notification) {
        let screen = NSScreen.main!.frame
        let w: CGFloat = min(1000, screen.width * 0.62)
        let h: CGFloat = 330
        // centred horizontally, near the top so your eyes stay by the camera
        let rect = NSRect(x: (screen.width - w) / 2,
                          y: screen.height - h - 90,
                          width: w, height: h)

        panel = KeyPanel(contentRect: rect,
                         styleMask: [.borderless, .nonactivatingPanel, .resizable],
                         backing: .buffered, defer: false)
        panel.level = .floating
        panel.isOpaque = false
        panel.hasShadow = true
        panel.isMovableByWindowBackground = true
        panel.backgroundColor = NSColor.black.withAlphaComponent(dim)
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.sharingType = .none          // capture exclusion request; test with your recorder
        panel.hidesOnDeactivate = false

        view = PrompterView(frame: panel.contentRect(forFrameRect: panel.frame))
        panel.contentView = view
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        view.rawText = readScript()
    }

    func readScript() -> String {
        let args = CommandLine.arguments
        let path = args.count > 1
            ? (args[1] as NSString).expandingTildeInPath
            : (("~/Documents/prompter.txt") as NSString).expandingTildeInPath
        if let s = try? String(contentsOfFile: path, encoding: .utf8), !s.isEmpty { return s }
        return """
        No script loaded.

        Press O to open a .txt file, or save your script to ~/Documents/prompter.txt

        ...

        space play/pause · up and down arrows change speed · plus and minus change text size · J and K jump between section breaks · R back to the top · D dims the background · Q quits.
        """
    }

    func openFile() {
        let p = NSOpenPanel()
        p.allowedFileTypes = ["txt", "md"]
        p.allowsMultipleSelection = false
        if p.runModal() == .OK, let url = p.url,
           let s = try? String(contentsOf: url, encoding: .utf8) {
            view.rawText = s
        }
    }

    func resize(dw: CGFloat, dh: CGFloat) {
        var f = panel.frame
        f.size.width = max(360, f.size.width + dw)
        f.size.height = max(140, f.size.height + dh)
        f.origin.y -= dh
        panel.setFrame(f, display: true, animate: false)
    }
}

// MARK: - Keys

final class KeyHandlingApp: NSApplication {
    override func sendEvent(_ event: NSEvent) {
        if event.type == .keyDown,
           let d = delegate as? AppDelegate, let v = d.view {
            let chars = event.charactersIgnoringModifiers?.lowercased() ?? ""
            switch event.keyCode {
            case 49: v.playing.toggle(); return                       // space
            case 126: v.speed = min(300, v.speed + 5); return         // up
            case 125: v.speed = max(5, v.speed - 5); return           // down
            default: break
            }
            switch chars {
            case "=", "+": v.fontSize = min(96, v.fontSize + 2); v.load(v.rawText); return
            case "-", "_": v.fontSize = max(14, v.fontSize - 2); v.load(v.rawText); return
            case "j": v.jump(1); return
            case "k": v.jump(-1); return
            case "r": v.playing = false; v.scrollTo(0); return
            case "[": d.resize(dw: -80, dh: 0); return
            case "]": d.resize(dw: 80, dh: 0); return
            case ",": d.resize(dw: 0, dh: -40); return
            case ".": d.resize(dw: 0, dh: 40); return
            case "d":
                d.dim = d.dim > 0.5 ? 0.35 : 0.88
                d.panel.backgroundColor = NSColor.black.withAlphaComponent(d.dim)
                return
            case "o": d.openFile(); return
            case "q": NSApp.terminate(nil); return
            default: break
            }
        }
        super.sendEvent(event)
    }
}

let app = KeyHandlingApp.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)     // no dock icon, no menu bar clutter
app.run()
