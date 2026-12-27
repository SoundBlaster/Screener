# Structural review · 2026-12-27

Run from the Screener repository root. Baseline `a295706f3ad734efa6dd9712121458c115d782a7` was clean in a new worktree before authoring. No dirty or untracked implementation inputs were used. The [input list](baseline.sha256) pins 55 files from that commit and the two new projection files separately. It excludes the changing drafts and this report. Compare the map and implementation independently when updating a contract.

## Tools

- SpecPM CLI 0.2.0, Python 3.10, `specpm.dev/v0.1`. The installed validator and CLI modules matched [SpecPM main](https://github.com/0al-spec/SpecPM/tree/a4c3ee3725f9121031875ddabb79fbc4f59741ee) by file digest. Format guidance came from the [RFC](https://github.com/0al-spec/SpecPM/blob/a4c3ee3725f9121031875ddabb79fbc4f59741ee/RFC/SpecGraph-RFC-0001.md) and the maintained self-spec.
- Hypercode CLI, existing debug binary. Its build revision is unknown. Use the binary digest to identify this check.

| Input | SHA-256 |
| --- | --- |
| SpecPM executable | `1c80370f940afd1be509c5bd53fb0c7c6d1bd558d8e6718fdf19b9179ae09142` |
| specpm/core.py | `af4ac664e47283d1175473a65cc03779ee5ed62b6bccc8a57ff4b2ca97718528` |
| specpm/cli.py | `ad74bb922cb3133626279443f06a65a05864d6b398791d52fe501d5886655f95` |
| Hypercode CLI | `44ce61494b3a88af849db10ebd7914638a8aa36427a98b2a9e336353dffe3cef` |

## Reproduction

With the tools on PATH, run the following from the repository root.

```sh
set -eu
shasum -a 256 -c specs/baseline.sha256
for package in . Motion; do
    specpm validate "$package" --json
    specpm inspect "$package" --json
done
hypercode parse docs/screener.architecture.hc
hypercode validate docs/screener.architecture.hc
hypercode parse specs/screener.hc
hypercode validate specs/screener.hc --hcs specs/screener.hcs
for profile in uikit:simulator appkit:macos swiftui:simulator swiftui:macos; do
    for operation in validate resolve; do
        hypercode "$operation" specs/screener.hc --hcs specs/screener.hcs \
            --ctx renderer="${profile%:*}" --ctx batch="${profile#*:}"
    done
done
```

Every command exited 0. Both package reports returned `valid`, zero errors and zero warnings. Each Hypercode validation returned `ok: no issues found`. Parse produced the 84-node original and 27-node projection. Resolution selected the corresponding view source and screenshot harness in all four cases. These independent selectors illustrate bindings. The SwiftUI renderer does not replace the UIKit or AppKit source in a screenshot harness.

| Package | Draft boundaries | Providers | Locally supplied requirements | Constraints with evidence references |
| --- | ---: | ---: | ---: | ---: |
| screener | 8 | 9 | 13 | 36 |
| screener.motion | 4 | 4 | 3 | 13 |

A separate YAML cross-check verified that each manifest lists every local spec exactly once, each provided ID appears once, each required ID has a local provider, and every constraint has an explicit evidence reference. Projection contract IDs match the eight baseline specs. All 57 hashes matched. All 55 original files matched the pinned Git objects. The ASP test link in the proposal pointed to the same Git blob as the local file.

## Validator version comparison

An auxiliary run of `PYTHONPATH="$SPEC_PM/src" "$SPEC_PM/.venv/bin/python" -m specpm.cli validate "$package" --json` used a second checkout at `b4c292427da193e660a41881a08c6620c395f035` with Python 3.12. Its `core.py` SHA-256 was `bba078a38f075c2dc5df78ed0f9b13ea7a7e30afb09967f54436e0d86126ce6e`. Both runs exited 0 with no errors. This revision warns for every dependency before considering sibling providers. All diagnostics were `warning`, `required_capability_unresolved`, field `requires.capabilities`, message `Required capability is not resolved by MVP validation: <id>`. The full list below groups the 13 and 3 messages by package and relative file.

| Package | File | IDs in diagnostic order |
| --- | --- | --- |
| screener | specs/session.spec.yaml | screener.trace.store, screener.capture.still |
| screener | specs/compositor.spec.yaml | screener.session.record |
| screener | specs/inspection.spec.yaml | screener.trace.store |
| screener | specs/window.spec.yaml | screener.compositor.window, screener.session.record, screener.trace.inspect |
| screener | specs/shots.spec.yaml | screener.session.record, screener.capture.still |
| screener | specs/workflow.spec.yaml | screener.session.record, screener.trace.inspect, screener.window.checkpoint, screener.shots.prepare |
| screener.motion | specs/acquisition.spec.yaml | screener.motion.scenario |
| screener.motion | specs/composition.spec.yaml | screener.motion.acquire |
| screener.motion | specs/delivery.spec.yaml | screener.motion.compose |

All dependency declarations remain in the drafts. The installed validator resolves them within their respective packages. An initial authoring pass also flagged the then-missing `specs/README.md` evidence path. The completed review matrix resolved that warning.

These checks establish structure, local references and source identity. They do not test current OS behavior, assert conformance, approve requirements or publish a package. Prior device reports retain their original scope. No Swift application or capture scenario ran during extraction.
