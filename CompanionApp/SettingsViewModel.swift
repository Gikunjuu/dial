import SwiftUI
import ScreenSaver

class SettingsViewModel: ObservableObject {
    private let defaults: UserDefaults

    @Published var appearance: String
    @Published var dial: String
    @Published var size: String
    @Published var movement: String
    @Published var lume: String
    @Published var seconds: Bool

    // Dial carousel scroll position
    @Published var dialScrollOffset: Int = 0

    init() {
        let d = ScreenSaverDefaults(forModuleWithName: "gikunju.design.dial.screensaver") ?? UserDefaults.standard
        d.register(defaults: [
            "appearance": "night",
            "dial": "Noir",
            "size": "Classic",
            "movement": "Mechanical",
            "lume": "Tritium Green",
            "seconds": true,
        ])
        self.defaults = d

        // Migrate from old boolean "night" key if "appearance" was never set
        if d.object(forKey: "appearance") == nil, d.object(forKey: "night") != nil {
            self.appearance = d.bool(forKey: "night") ? "night" : "day"
        } else {
            self.appearance = d.string(forKey: "appearance") ?? "night"
        }

        self.dial = d.string(forKey: "dial") ?? "Noir"
        self.size = d.string(forKey: "size") ?? "Classic"
        self.movement = d.string(forKey: "movement") ?? "Mechanical"
        self.lume = d.string(forKey: "lume") ?? "Tritium Green"
        self.seconds = d.object(forKey: "seconds") != nil ? d.bool(forKey: "seconds") : true

        // Center scroll on the selected dial
        if let idx = Palettes.dialNames.firstIndex(of: self.dial) {
            self.dialScrollOffset = max(0, min(idx - 2, Palettes.dialNames.count - 5))
        }
    }

    var movementDescription: String {
        switch movement {
        case "Quartz": return "Quartz tick"
        case "Digital": return "Smooth sweep"
        default: return "Mechanical sweep"
        }
    }

    func save() {
        defaults.set(appearance, forKey: "appearance")
        defaults.set(dial, forKey: "dial")
        defaults.set(size, forKey: "size")
        defaults.set(movement, forKey: "movement")
        defaults.set(lume, forKey: "lume")
        defaults.set(seconds, forKey: "seconds")
        defaults.synchronize()

        // Synchronous and fast (a file copy plus two lightweight process launches,
        // single-digit milliseconds): the app calls NSApp.terminate(nil) right after
        // save() returns, so this must finish before then rather than racing it on a
        // background queue.
        if mirrorToSandboxedScreenSaverHost() {
            forceScreenSaverHostRefresh()
        }
    }

    // cfprefsd caches the sandboxed screensaver extension's preferences in memory and
    // won't notice our direct file write on its own. Restarting cfprefsd (it relaunches
    // in milliseconds, no data loss) clears that cache, and killing the extension host
    // forces it to relaunch fresh on next preview/activation so it re-reads from disk
    // instead of serving a stale in-memory value. Only run this when we actually changed
    // something worth refreshing for.
    private func forceScreenSaverHostRefresh() {
        for name in ["cfprefsd", "legacyScreenSaver"] {
            guard processIsRunning(named: name) else { continue }
            let p = Process()
            p.executableURL = URL(fileURLWithPath: "/usr/bin/killall")
            p.arguments = [name]
            try? p.run()
        }
    }

    private func processIsRunning(named name: String) -> Bool {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
        p.arguments = ["-x", name]
        p.standardOutput = FileHandle.nullDevice
        p.standardError = FileHandle.nullDevice
        try? p.run()
        p.waitUntilExit()
        return p.terminationStatus == 0
    }

    // macOS hosts legacy .saver plugins inside a sandboxed `legacyScreenSaver.appex`
    // extension, which has its own private ByHost preferences container isolated from
    // the one this (unsandboxed) app writes to. Copy the just-written plist into that
    // container so the running screensaver picks up live changes. Returns whether any
    // container copy actually happened.
    @discardableResult
    private func mirrorToSandboxedScreenSaverHost() -> Bool {
        let fm = FileManager.default
        let home = fm.homeDirectoryForCurrentUser
        let byHostDir = home.appendingPathComponent("Library/Preferences/ByHost")
        guard let files = try? fm.contentsOfDirectory(at: byHostDir, includingPropertiesForKeys: nil),
              let sourceFile = files.first(where: { $0.lastPathComponent.hasPrefix("gikunju.design.dial.screensaver.") })
        else { return false }

        let containerNames = [
            "com.apple.ScreenSaver.Engine.legacyScreenSaver",
            "com.apple.ScreenSaver.Engine.legacyScreenSaver.x86-64",
        ]
        var didMirror = false
        for containerName in containerNames {
            let containerRoot = home.appendingPathComponent("Library/Containers/\(containerName)")
            guard fm.fileExists(atPath: containerRoot.path) else { continue }
            let destDir = containerRoot.appendingPathComponent("Data/Library/Preferences/ByHost")
            try? fm.createDirectory(at: destDir, withIntermediateDirectories: true)
            let dest = destDir.appendingPathComponent(sourceFile.lastPathComponent)
            try? fm.removeItem(at: dest)
            if (try? fm.copyItem(at: sourceFile, to: dest)) != nil {
                didMirror = true
            }
        }
        return didMirror
    }
}
