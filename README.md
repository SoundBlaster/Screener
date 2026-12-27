# Screener

![Screener MCP — captured UI frames on a timeline](docs/assets/screener-mcp-hero.png)

**The animation is over. Your agent is still taking a screenshot.**

A menu flashes, a sheet jumps, a loading state disappears. By the time your coding
agent looks, the UI has moved on — and you are left describing what you saw.

Screener gives your agent a visual history of your **iOS or macOS app**: captured
frames and named events on a timeline. Record a short reproduction, then let the
agent browse a contact sheet, open individual frames, and relate them to your code
through a local, read-only **MCP server**.

**Reproduce → capture → inspect with your agent.** No cloud service or account.

> **[v0.2.0](https://github.com/SoundBlaster/Screener/releases/tag/v0.2.0).**
> Screener records sampled keyframes, not video. It helps investigate transient UI,
> but sampling can miss a fast transition and hierarchy capture may omit intermediate
> animation states. It does not guarantee every animation frame or exact system glass.

## Quick start: iOS Simulator → your agent

Use macOS 15 or later and Xcode with Swift 6.2.3 or later.
The MCP server uses MCP Swift SDK 1.x. Choose an MCP client that displays images.
ScreenerKit supports iOS 16 and later. This example uses UIKit. SwiftUI apps can
capture their hosting window with the same adapter.

### 1. Add the package

In Xcode, choose **File → Add Package Dependencies**, enter:

```text
https://github.com/SoundBlaster/Screener
```

Select **Exact Version → 0.2.0**, then add **ScreenerKit** to your app target.
For a `Package.swift` project, use:

```swift
// In dependencies:
.package(url: "https://github.com/SoundBlaster/Screener", exact: "0.2.0")
// In your app target's dependencies:
.product(name: "ScreenerKit", package: "Screener")
```

### 2. Record a short reproduction

Add this helper to your app. It captures 20 window keyframes into a local `.vtrace`
bundle and closes the session, including when capture fails.

```swift
#if DEBUG
import UIKit
import ScreenerKit

@MainActor
func recordUI(in window: UIWindow) async throws -> URL {
    let recorder = Screener()
    let trace = try await recorder.startSession(
        name: "ui-reproduction",
        appBundleID: Bundle.main.bundleIdentifier ?? "example.app",
        tracesDirectory: URL.documentsDirectory.appending(path: "ScreenerTraces")
    )
    let capture = ScreenerCaptureSession(screener: recorder)
    do {
        try await recorder.mark("Reproduction.started")
        for index in 0..<20 {
            try await capture.capture(
                from: UIKitCaptureSource(view: window),
                reason: "sample-\(index)"
            )
            try await Task.sleep(for: .milliseconds(100))
        }
        try await recorder.stopSession()
        return trace
    } catch {
        try? await recorder.stopSession()
        throw error
    }
}
#endif
```

Call it from a Debug button in your `UIViewController`, then reproduce the issue
while it records:

```swift
#if DEBUG
Task { @MainActor in
    guard let window = self.view.window else { return }
    do {
        let trace = try await recordUI(in: window)
        print("Trace ready: \(trace.path)")
    } catch {
        print("Capture failed: \(error)")
    }
}
#endif
```

The 100 ms sleep is a pause **between** captures, not a frame-rate promise: rendering
and PNG writes add time. Adjust the sample count and pause for your reproduction.
Use `recorder.mark("Menu.opened")` in your own recording flow to label an event.

### 3. Copy the trace to your Mac

After **Trace ready** appears, find your booted Simulator's UUID:

```sh
xcrun simctl list devices booted
```

Replace `SIMULATOR_UUID` and `YOUR_APP_BUNDLE_ID` below. The bundle ID is in your
app target's **Signing & Capabilities** settings.

```sh
APP_DATA=$(xcrun simctl get_app_container SIMULATOR_UUID YOUR_APP_BUNDLE_ID data)
mkdir -p "$HOME/ScreenerTraces"
cp -R "$APP_DATA/Documents/ScreenerTraces/." "$HOME/ScreenerTraces/"
```

### 4. Connect the MCP server

In a separate Terminal, build the matching release on your Mac:

```sh
git clone --branch v0.2.0 https://github.com/SoundBlaster/Screener.git
cd Screener
swift build -c release --product screener-mcp
SCREENER_BIN="$(swift build -c release --show-bin-path)/screener-mcp"
echo "$SCREENER_BIN"
```

For **Codex CLI**, register that binary:

```sh
codex mcp add screener -- "$SCREENER_BIN" --traces-dir "$HOME/ScreenerTraces"
```

Start a new agent session to load the server. For another MCP client, use its
stdio-server settings with the absolute path printed above and your trace directory:

```json
{
  "mcpServers": {
    "screener": {
      "command": "/absolute/path/to/screener-mcp",
      "args": ["--traces-dir", "/Users/you/ScreenerTraces"]
    }
  }
}
```

### 5. Ask your agent to inspect what happened

```text
Use Screener to inspect my latest ui-reproduction session.
Read its timeline and contact sheet, then open the relevant individual frames.
Explain the visible UI changes and help locate the cause in my code.
Distinguish what the captured frames show from anything they may have missed.
```

| MCP tool | What your agent gets |
| --- | --- |
| `screener.sessions` | Available recording sessions |
| `screener.timeline` | Ordered markers and frame records |
| `screener.contact_sheet` | A numbered grid of captured frames |
| `screener.frame` | An individual image by session and record ID |

By default the server reads local trace files; recordings happen through the
app-side SDK. An optional macOS mode can start a local trace and capture
explicitly requested checkpoints of a selected external window. It does not
drive the application or capture continuously. See the
[window recording guide](docs/capture-guide.md#opt-in-mcp-window-recording).
Your MCP client's model and data-handling settings determine where images go
after the client reads them.

## Choose the right capture

- **UIKit / AppKit:** capture an existing window or view. UIKit uses its current
  display scale. Useful for layout, state changes, and visual history; blur, glass,
  overlays, and GPU content can differ from the screen.
- **SwiftUI:** render an explicit subtree, or capture its hosting window through
  UIKit / AppKit.
- **Simulator materials:** pair the trace with `simctl` screenshots to check glass.
- **Experimental ScreenCaptureKit:** opt-in capture on a physical iOS 27 device
  with recording permission. Its roughly one-second sampling targets materials
  and stable states; it is not a fast-animation backend.

See the [capture and MCP guide](docs/capture-guide.md) for backend examples,
physical-device constraints, pagination, storage, and architecture.
The [UIKit fixture](Examples/UIKitCaptureFixture/README.md) and
[Air session report](docs/validation/screen-capture-session-2026-10-09/README.md)
show what has actually been checked.

## Documentation

The DocC catalogs include an API reference, a guided first-trace tutorial, and
articles on recording, capture backends, and MCP inspection. See the
[documentation guide](docs/documentation.md) for local builds, platform-specific
references, and publishing through GitHub Pages or Swift Package Index.

The [draft SpecPM contracts](specs/README.md) cover capture, inspection
and screenshot workflows at a pinned source revision. The separate
[Motion proposal](Motion/README.md) outlines a video experiment.

## Automate App Store screenshots

![Screener screenshot skill — devices, capture and App Store](.agents/skills/screener-app-store-screenshots/assets/hero-app-store-screenshots.png)

Use [`$screener-app-store-screenshots`](.agents/skills/screener-app-store-screenshots/SKILL.md)
to give your app a repeatable screenshot command: launch, navigate real controls,
capture named screens, and collect native PNGs with a labelled review gallery.
It supports iOS/iPadOS Simulator and an experimental macOS whole-window adapter.

The first integration adds flag-gated app/test adapters, readiness policy and a UI
scenario; later runs reuse them across configured languages and orientations or
window profiles. Each checkpoint pairs a Screener image with a system reference.
Review the prepared system PNGs before selecting store assets; Apple upload is
separate. This workflow uses ScreenerKit in the app and does not require an MCP server.

After installing the plugin below, ask your agent:

```text
Use $screener-app-store-screenshots to integrate or rerun this app's screenshot
batch, then show the native system PNGs and review gallery.
```

## Give your agent the workflow

The optional [Screener skill](.agents/skills/screener-visual-trace/SKILL.md) teaches
Codex how to choose a capture backend and verify the resulting evidence.
Install the skills-only plugin:

```sh
codex plugin marketplace add SoundBlaster/Screener
codex plugin add screener@screener-local
```

Then ask it to use `$screener-visual-trace`, or use
[`$screener-app-store-screenshots`](.agents/skills/screener-app-store-screenshots/SKILL.md)
to integrate a repeatable Simulator or macOS window screenshot batch with real UI checkpoints,
paired Screener/system PNGs and a review gallery. The screenshot skill includes
a reusable runner, PNG preparer and app/test adapters; app-specific navigation
and readiness remain in the consuming repository. The plugin does not install the SDK or
register the MCP server. Screenshot batches need ScreenerKit linked into the app;
they do not use the MCP server. See the
[plugin guide](docs/capture-guide.md#codex-skill-and-plugin) for project-local use.

## Try the macOS demo or contribute

```sh
swift run --package-path Examples/ScreenerFixture
```

Choose **Start recording**, advance the fixture state, capture frames, and stop.
To inspect these traces, point the MCP server at
`$HOME/Library/Caches/ScreenerFixture/Traces`.

Run package tests with `swift test`. For warm-cache timeline and contact-sheet measurements:

```sh
swift run -c release screener-benchmarks --records 10000 --frames 400 --iterations 100
```

Each query gets three untimed warm-ups. Runs with 100+ samples report median/p95;
shorter runs report median/max. See the [benchmark guide](docs/capture-guide.md#benchmarks)
for interpretation.

See the [product scope](docs/PRD.md),
[implementation roadmap](docs/roadmap.md),
[architecture decisions](docs/adr), and [changelog](CHANGELOG.md).
Screener is open source under the [MIT License](LICENSE).

## In use: BuildHunter

This 44-frame overview follows BuildHunter from launch through menu interactions,
opening a workspace, and changes to its chart. A sequence like this gives your
agent context to compare UI states and inspect the frames around a change, instead
of relying on a single screenshot of the final screen.

[![BuildHunter UI sequence: launch, menus, workspace, and chart changes](docs/assets/buildhunter-ui-sequence.jpg)](docs/assets/buildhunter-ui-sequence.jpg)

*Open the image at full size to inspect the numbered frames.*
