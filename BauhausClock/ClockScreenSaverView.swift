import ScreenSaver

@objc(ClockScreenSaverView)
class ClockScreenSaverView: ScreenSaverView {

    private var displayTimer: Timer?
    private var driftX: CGFloat = 0
    private var driftY: CGFloat = 0
    private var lastDriftTime: Date = Date()
    private var lastSyncTime: Date = Date()

    private lazy var defaults: ScreenSaverDefaults? = {
        guard let id = Bundle(for: type(of: self)).bundleIdentifier else { return nil }
        let d = ScreenSaverDefaults(forModuleWithName: id)
        d?.register(defaults: [
            "appearance": "night",
            "dial": "Noir",
            "size": "Classic",
            "movement": "Mechanical",
            "lume": "Tritium Green",
            "seconds": true,
        ])
        return d
    }()

    // MARK: - Settings Accessors

    private var dialName: String { defaults?.string(forKey: "dial") ?? "Noir" }
    private var clockSize: String { defaults?.string(forKey: "size") ?? "Classic" }
    private var movementType: String { defaults?.string(forKey: "movement") ?? "Mechanical" }
    private var lumeName: String { defaults?.string(forKey: "lume") ?? "Tritium Green" }
    private var showSeconds: Bool { defaults?.bool(forKey: "seconds") ?? true }

    private var isNight: Bool {
        let mode = defaults?.string(forKey: "appearance") ?? "night"
        switch mode {
        case "day": return false
        case "system":
            return effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        default: return true
        }
    }

    private var palette: ClockPalette {
        if isNight {
            return Palettes.nightPalette(lume: lumeName)
        }
        return Palettes.dials[dialName] ?? Palettes.dials["Noir"]!
    }

    // Flip coordinate system to match SVG (Y goes down from top-left)
    override var isFlipped: Bool { true }

    // MARK: - Init

    override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        updateAnimationInterval()
    }

    // Redraw only as often as the face can actually change. Quartz ticks
    // once/sec and Mechanical steps 8x/sec — repainting at 60fps between
    // those ticks was pure wasted CPU on visually-identical frames.
    private func updateAnimationInterval() {
        guard showSeconds else {
            animationTimeInterval = 1.0
            return
        }
        switch movementType {
        case "Quartz":
            animationTimeInterval = 1.0
        case "Mechanical":
            animationTimeInterval = 1.0 / 8.0
        default: // Digital — smooth continuous motion
            animationTimeInterval = 1.0 / 60.0
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) not supported")
    }

    // MARK: - Lifecycle

    override func startAnimation() {
        super.startAnimation()
    }

    override func stopAnimation() {
        super.stopAnimation()
    }

    // MARK: - Drawing

    override func draw(_ rect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }

        // Periodically synchronize preferences to pick up updates from companion app
        let now = Date()
        if now.timeIntervalSince(lastSyncTime) > 1.0 {
            defaults?.synchronize()
            lastSyncTime = now
            updateAnimationInterval()
        }

        // Update burn-in drift every 45 seconds
        if now.timeIntervalSince(lastDriftTime) > 45 {
            driftX = CGFloat.random(in: -4...4)
            driftY = CGFloat.random(in: -4...4)
            lastDriftTime = now
        }

        let pal = palette

        // Fill background
        ctx.setFillColor(pal.bg.cgC)
        ctx.fill(bounds)

        // Apply drift offset
        ctx.saveGState()
        ctx.translateBy(x: driftX, y: driftY)

        ClockRenderer.draw(
            in: ctx,
            size: bounds.size,
            pal: pal,
            now: now,
            clockSize: clockSize,
            showSeconds: showSeconds,
            night: isNight,
            movement: movementType
        )

        ctx.restoreGState()
    }

    override func animateOneFrame() {
        setNeedsDisplay(bounds)
    }

    // MARK: - Configure Sheet

    override var hasConfigureSheet: Bool { false }
    override var configureSheet: NSWindow? { nil }
}
