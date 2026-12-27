# Screener Motion · design review

This is a draft [SpecPM package](specpm.yaml) for a possible extension of Screener. No Swift product, recording command or export API ships here. [ADR-0008](../docs/adr/ADR-0008-motion.md) proposes the repository boundary. The [existing Screener contracts](../specs/README.md) describe today's capture tools.

## What would a producer get?

A local movie, the sources it used and a short report explaining which frames came from the app. A new build can repeat the same scenario. A reviewer can trace a shot back to a take and distinguish a real transition from an editorial change.

| Draft contract | Producer input | Result to inspect |
| --- | --- | --- |
| [Scenario](specs/scenario.spec.yaml) | Isolated demo state, build, display profile, named actions and expected state | A run with ordered observations and an explicit outcome |
| [Acquisition](specs/acquisition.spec.yaml) | Run, chosen source, permission and capture limits | An immutable finalized take or a failed attempt with diagnostics |
| [Composition](specs/composition.spec.yaml) | Takes, timed component views, cuts, crop and target format | A mapping from output frames to their source and a list of transformations |
| [Delivery](specs/delivery.spec.yaml) | Composition, review criteria and a local destination | A decodable movie and a report linked to the inputs |

The constraints propose an interface between roles. Implementation choices, including Swift Render, remain open. Scenarios describe app actions. Component scenes sample explicitly supplied state as a function of time. Native capture observes a live application whose scheduler and system animations run independently.

## First experiment · a private item among 24 photos

Use the ASP Playground with synthetic fixtures. The source app owns the labels, data, timing of user actions and authorization result. Limit the first film to deselecting one item and confirming the adjusted selection. This example supplies test inputs for the proposal. It records no test result.

| Output interval at 60 fps | Expected event or cut | Review evidence |
| --- | --- | --- |
| [0, 120) | Establish 24 selected photos including a schematic mortgage statement | Initial state and the selected item's stable identity |
| [120, 300) | Focus on the statement, deselect it and hold on 23 selected | The item's selection changed in the app. Compare the visible counter with the state observation |
| [300, 480) | Return to the grant card and hold on “Allow 23 Photos” | Readable native control, continuous glass and background, same selection |

These are edit windows. Record actual action times independently. A missing state fails the take even when the editor could recreate the label. The final button is a request. Demonstrating enforcement would require a separate operation on the excluded resource and its observed outcome.

The [existing ASP test](https://github.com/0al-spec/agent-surface/blob/f7e9b5dcb69295d5a70e59bf6727e35beaac5850/reference/adoption/ios-playground/AgentSurfacePlaygroundUITests/GrantJourneyTests.swift#L745-L799)
provides the checkpoint names. In `testExcludePhotoAndUndoFromLog`, the test expects
`scope.item.2` to move from selected to excluded, then checks the updated grant
label. The later scope probe is a separate assertion. The test source is a
scenario reference only. Its full-file SHA-256 is
`7e68506712f9489366ed64f6e121430d548c33bf4dde26b0d95ed8b92d8e52d7`.

## Review matrix

| Case | Draft claims | Evidence requested before acceptance | Decision owner |
| --- | --- | --- | --- |
| Repeat the nominal run twice | scenario_identity, scenario_observe, composition_evidence, delivery_lineage | Separate run IDs, same fixture and ordered state checks, output can be traced to each take | App integrator |
| Wrong build, missing item, timeout or cancellation | scenario_observe, scenario_cancel, acquisition_close | Failure includes last observed checkpoint, collection ends, no successful output for that run | App integrator |
| Native glass in light and dark | acquisition_source, composition_geometry | Compare a settled crop with a same-device system reference in each appearance. Inspect the transition in motion | Designer |
| Declined permission, source disappears or switches owner | acquisition_source, acquisition_close | No unauthorized capture, no substitute surface, explicit terminal outcome | Capture maintainer |
| Slow encoder, invalid sample or storage limit reached | acquisition_budget, acquisition_time, delivery_verify | Measure queue high-water mark and sample times. Distinguish observed drops, measured gaps and unavailable counters | Capture maintainer |
| End of movie, repeated time or missing target | composition_clock, composition_geometry | For the proposed 8-second 60 fps profile, frames 0 through 479 exist, 480 is out of range. Resolve a repeated index to the same edit decisions | Renderer maintainer |
| Interrupted export or damaged file | delivery_verify, delivery_publish | Reject a truncated output and preserve the previous successful movie. Verify partial-file disposition | Export maintainer |

All rows are proposed. No capture or rendering run has supplied this evidence. Approve tolerances for glass, timing and memory after measuring a reference run. The first review decision is whether the real card survives acquisition and composition with legible controls and attributable selection state.
