# Dial

A Bauhaus-inspired analog clock screensaver for macOS, built natively with Core Graphics. Originally inspired by [bauhausclock.com](https://bauhausclock.com/) by [@_atilla1](https://x.com/_atilla1), built from scratch as a personal challenge and a way to learn Swift.

**[Download Dial.dmg](https://github.com/Gikunjuu/dial/releases/latest/download/Dial.dmg)** · Write-up at **[gikunju.design/dial](https://gikunju.design/dial)**

---

<p align="center">
  <img src="screenshots/dial-sky-blue.png" width="49%" alt="Dial, Sky Blue palette" />
  <img src="screenshots/dial-yellow.png" width="49%" alt="Dial, Yellow palette" />
  <br/>
  <img src="screenshots/dial-rose.png" width="49%" alt="Dial, Rose palette" />
  <img src="screenshots/dial-pistachio.png" width="49%" alt="Dial, Pistachio palette" />
  <br/>
  <img src="screenshots/dial-white.png" width="49%" alt="Dial, White palette" />
</p>

<p align="center">
  <img src="screenshots/dial-screensaver-picker.png" width="45%" alt="Dial in macOS System Settings, Screen Saver" />
  <img src="screenshots/dial-companion-app.png" width="45%" alt="Dial companion settings app" />
</p>

---

## Features

- **16 dial palettes**: White, Turquoise, Glacier, Ocean, Tennis, Signal Blue, Salmon, Yellow, Beige, Pistachio, Lavender, Rose, Sky Blue, Cream, Slate, Noir
- **3 movement types**: Quartz (1 Hz tick), Mechanical (4 Hz / 28,800 bph sweep), Digital (smooth continuous)
- **Night mode**: 9 lume colors: Tritium Green, Amber, Swiss BGW9, Ice Blue, Red, Lavender, Rose, Seafoam, White
- **Burn-in protection**: subtle position drift every 45 s
- **Settings panel**: slide-in on click; Classic / Compact size, second hand toggle
- **Grain texture**: deterministic LCG noise over the full viewport, soft-light blended

## Project Structure

```
dial/
├── BauhausClock/
│   ├── ClockScreenSaverView.swift  # ScreenSaver.framework entry point
│   ├── ClockRenderer.swift         # Pure Core Graphics rendering engine
│   ├── Palettes.swift              # NSColor palette definitions (16 dials)
│   └── Info.plist
├── preview.swift                   # Standalone preview app with settings HUD
├── build.sh                        # Build .saver bundle (no Xcode required)
├── build-preview.sh                # Build preview app for fast iteration
└── project.yml                     # XcodeGen spec (optional, for IDE use)
```

## Building

### Prerequisites

- macOS 13+
- Xcode Command Line Tools (`xcode-select --install`)

### Quick build

```bash
./build.sh
```

Output: `build/Dial.saver`

### Preview app (fast iteration)

For development, use the standalone preview app instead of installing the screensaver:

```bash
./build-preview.sh && ./build/BauhausPreview
```

This opens a resizable window with the clock rendering live at 60fps. Click the **gear icon** in the toolbar to open a floating settings panel where you can switch dials, toggle night mode, change lume colors, size, and seconds, all in real time.

CLI flags also work:

```bash
./build/BauhausPreview --dial Turquoise
./build/BauhausPreview --night --lume Amber
./build/BauhausPreview --compact --no-seconds
```

### Install screensaver

```bash
open build/Dial.saver
# macOS will prompt, click "Install for this user only"
```

Or copy manually:

```bash
cp -R build/Dial.saver ~/Library/Screen\ Savers/
```

Then open **System Settings, Screen Saver** and select **Dial**.

### Optional: Xcode project (via XcodeGen)

```bash
brew install xcodegen
xcodegen generate
open Dial.xcodeproj
```

## Design Notes

- **Hands**: leaf/lozenge CGPath; 6-stop metallic gradient (edge to mid to highlight) plus drop shadow
- **Hour indices**: capsule rounded rects at all 12 positions; same 2-layer metallic treatment
- **Minute ticks**: 48 fine gray lines at `fR * 0.94-0.98` (skipping hour positions)
- **Face/background**: same color (no bezel or outer border); deterministic LCG grain overlay
- **Center hub**: 5-layer concentric ring assembly
- **Typography**: Jost Medium via CoreText (geometric Bauhaus-era typeface); fallback: Helvetica Neue

## Known Differences from the Original

- Typography uses Jost rather than the original's custom in-house typeface
- Hand bezier curves are close but not identical (real hands may have concave edges)
- Palette colors are approximated from marketing thumbnails, not extracted from the binary
- Settings panel is basic; original has a polished native macOS sheet
- Multi-language support (EN/FR/DE/ES/IT/JA/ZH/RU/TR/AR) not implemented
- Day/Night auto-switching via `NSAppearance` not yet wired up

## Tech Stack

- Swift 5, ScreenSaver.framework, AppKit, CoreText, CoreGraphics
- macOS 13+ (arm64)
- No third-party dependencies

## Credits

Original design by [@_atilla1](https://x.com/_atilla1), inspired by the Junghans Max Bill watch dial.
This is an independent open-source reimplementation for personal/educational use.

Made by [Collins Gikunju](https://gikunju.design), a product designer and design engineer.
