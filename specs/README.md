# Screener contracts for review

**Question for an integrator** — Given an application event, which image can I show a reviewer, and what does it establish?

These drafts recover the capture, inspection and screenshot workflows at
[`a295706`](https://github.com/SoundBlaster/Screener/tree/a295706f3ad734efa6dd9712121458c115d782a7).
The [root SpecPackage](../specpm.yaml) describes the existing project.
[Motion](../Motion/README.md) has a separate proposal and capability index.
Both specification versions start at 0.1.0 independently of the SDK release.
Every constraint is open for review. Normative wording records the proposed contract.

## Choose a path

- **A marker and a view in your own app.** Open a fresh trace, mark the event, capture one frame and await persistence. Preserve any error, even if stop succeeds. Look up the session and frame by UUID. The marker describes an app event. The image shows what that renderer captured later.
- **A system material or a GPU surface.** Use the platform-specific compositor path where supported. On Simulator, keep a separate system reference. A hierarchy image can have the correct pixel size and still omit visible content.
- **Another app's macOS window.** Start the host with an explicit recording directory, choose the exact window and owner, request each checkpoint, then stop. Read access alone grants no window tools.
- **A localized set for review.** Supply app-specific readiness and navigation. Keep the app and system captures paired by checkpoint. Review the system image before selecting a release asset.

## Coverage and decisions

The [original map](../docs/screener.architecture.hc) includes planned roles.
The [observed projection](screener.hc) preserves its shared IDs, folds renderer
alternatives into [profiles](screener.hcs) and adds the external window controller
and screenshot scripts. Nesting denotes composition. Contexts select bindings
for inspection only. They do not activate a platform or grant access.

Each row links a consumer question to the draft constraints, source anchors and
remaining decision. **Source** means code reading, **test** means a stated test
expectation, **report** means an earlier observation on its recorded profile,
and **inferred** identifies a duty shared by the host and the components.
All paths and symbols below use the [frozen inputs](baseline.sha256).

| Role and question | Draft claims and contribution | Assembly condition and evidence | Owner decision |
| --- | --- | --- | --- |
| TraceFormat · Can I read a live trace? | [trace](trace.spec.yaml) · trace_format, trace_order, trace_blob, trace_prefix | Core writer publishes blobs before references. Reader.timelineResult returns the complete prefix. Source and TraceBundleTests | Storage maintainer to decide orphan retention and recovery after a write failure |
| Capture · Can my producer recycle a buffer? | [capture](capture.spec.yaml) · capture_lifetime, capture_sample, capture_orientation | Copied inputs can be reused after initialization. Direct CGImage backing must survive the awaited write. Source in CapturedImage and CapturedFrame | Producer to declare color, orientation and ownership |
| CaptureBackend · Will the image show glass? | [capture](capture.spec.yaml) · capture_ui, capture_subtree | Profile-specific UIKit, AppKit and SwiftUI sources. [Simulator comparison](../docs/validation/glass-research-2026-10-09/README.md) is historical | UI reviewer to select an appropriate reference on each build |
| Runtime · When is a session complete? | [session](session.spec.yaml) · session_state, session_order, session_time, session_close | Screener.enqueue preserves event order. The caller must separately retain capture failures. Source and ScreenerTests | Host to track successful checkpoints and stop producers first |
| Compositor.CurrentApp · Can I reconstruct the transition? | [compositor](compositor.spec.yaml) · compositor_device, compositor_sample, compositor_stop | ScreenCaptureKitSession keeps only the latest pending sample. [Air report](../docs/validation/screen-capture-session-2026-10-09/README.md) covers settled states | Capture maintainer to measure continuous recording separately |
| Compositor.Window · Can I capture this owner? | [compositor](compositor.spec.yaml) · compositor_window, compositor_identity | ScreenCaptureKitWindowSource checks PID, ID and size. [Dreams report](../docs/validation/packaged-backend-2026-10-12/README.md) covers one GPU fixture | Host to confirm that the current window still serves the intended role |
| Utility · What is safe to resolve? | [inspection](inspection.spec.yaml) · inspect_roots, inspect_paging, inspect_frame, inspect_identity | TraceCatalog enumerates roots and resolves record IDs. Source and TraceCatalogTests | Operator to avoid divergent copies with one UUID. Catalog ordering and lookup ordering differ |
| WindowRecording · What may an agent initiate? | [window](window.spec.yaml) · window_enable, window_start, window_request, window_close | Explicit CLI option plus OS access. WindowRecordingController validates each request. [Earlier run](../docs/validation/mcp-window-capture-2026-11-10.md) and tests | Host to decide recovery after interrupted stop. No active session can be resumed through this interface |
| Screenshots · Is the batch ready? | [shots](shots.spec.yaml) · shots_install, shots_config, shots_pair, shots_collect, shots_prepare, shots_pixels | Installer, harness, UI test, collect and prepare each cover one handoff. Source and test_tools.py | App team to keep the presentation stable between acknowledgement and reference capture |
| System · What can a reviewer conclude? | [workflow](workflow.spec.yaml) · workflow_profile, workflow_identity, workflow_completion, workflow_review | Inferred host obligations across capture and review. The host retains build, display, run and failure context outside the trace where necessary | App team to approve evidence quality and pixel distribution. No automatic redaction assumption |

## Scenarios to walk through

| Input or transition | Expected observation and remaining limit |
| --- | --- |
| Start → marker → still → successful stop | Read the named keyframe by record UUID. A preceding marker and a later frame are separate observations. |
| Empty root, open trace, incomplete last line | Discovery can be empty. A known trace can have zero complete records. Refresh later. A malformed complete line fails instead. |
| Slow encoding or failed append | A later marker waits its turn. An append error can leave an unreferenced PNG. Count successful records, not files. |
| Picker cancelled or producer fails | Inspect startup error and terminal failure, await producer shutdown and close the trace. No successful take follows from the stopped marker alone. |
| macOS owner disappears, capture 257, overlapping stop | Expect an error and no new successful capture for the rejected request. Retry stop after an in-flight capture settles. |
| Simulator versus physical Air | Simulator uses a separate system screenshot. The Air report observed 420f converted via Core Image. Direct ingestion through the public packed RGB buffer initializer would reject that format. |
| Changed raw screenshot or missing pair | Reject preparation. Repeat collection when incomplete. A prepared gallery says nothing about App Store approval. |
| Build, source or profile changes | Check the pinned file identities, revisit affected bindings and dependent claims. Repeat any runtime comparison for the new profile. A map-only edit changes the description. |

## Passes and next boundary

1. Inspected the existing HC and traced a single frame through capture, recorder, storage and reader.
2. Reconciled optional capture and MCP with current code. Added the two screenshot profiles. Kept user-facing contracts above individual helper types.
3. Assigned cross-component obligations to the host and isolated [the Motion experiment](../Motion/README.md). See the [validation record](validation.md).

**Folded** — session and marker API into Runtime, PNG encoding into recording,
blob publication into TraceFormat, catalog paging and image presentation into
inspection, platform templates into the batch contract. TestSupport supplies
expectations. The benchmark executable, transport compatibility helpers and
fixture internals are outside this consumer goal.

**Unresolved or deferred** — policy-driven sampling, retention, redaction,
remote device discovery, frame diff and automatic semantic inference from the
broader map carry no capability claim here. The next boundary to review is
the handoff from an authorized live source to a bounded movie writer. Measure
time correspondence, consent loss, queue pressure and finalization before
accepting the proposed [acquisition contract](../Motion/specs/acquisition.spec.yaml).
