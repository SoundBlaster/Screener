# ADR-0008 — Keep Motion alongside the capture SDK

Status: Proposed for review
Date: 2026-12-27

## Context

A product team wants to film an interaction in its shipping UI, change framing
and timing, and repeat the shoot after a design change. A developer investigating
that same interaction needs the unedited source and the event history.

[ADR-0002](ADR-0002-vtrace-bundle-and-sparse-keyframes.md) permits sparse traces.
[ADR-0006](ADR-0006-capture-backends-and-custom-frame-ingestion.md) leaves continuous
capture contingent on separate lifecycle and backpressure evidence.
[ADR-0007](ADR-0007-opt-in-mcp-window-recording.md) enables individual macOS
checkpoints through an opt-in server. None supplies a movie clock.

## Proposal

Keep the [Motion draft](../../Motion/README.md) in this repository with its own
SpecPM manifest. If the pilot succeeds, isolate renderer dependencies and higher
deployment requirements in a separate Swift package under Motion. Keep the root
SDK and default MCP tool set usable without a renderer or recording authority.

Reuse session identifiers, semantic checkpoints and capture experience. Preserve
the original trace and raw take separately. A run associates both with the build,
scenario and source profile. Continuous capture needs its own bounded lifecycle,
authorization, timing and finalization path. A component render can instead
compute its pixels at a chosen time. Record the chosen source for each shot.

## Consequences

- The consuming app owns deterministic demo data, navigation, state assertions
  and the lifetime of any live UI. A production clip cannot substitute for a
  runtime assertion.
- An editor can change timing without changing the evidence. Reviewers need
  the mapping from composition time to source time, including holds and cuts.
- An initial CLI or library pilot can compare acquisition routes before the team
  chooses a renderer, editor, distribution model or new MCP tools.

## Alternatives and review

Encoding the diagnostic timeline as a movie would hide intervals for which no
pixels exist. Placing rendering dependencies on the root SDK would couple app
integration to production tooling. Reconsider a separate repository if release
ownership or dependency isolation requires it.

Review the [ASP pilot and failure cases](../../Motion/README.md#review-matrix)
before accepting a public API. This record changes no current permission,
trace format, package deployment target or release policy.
