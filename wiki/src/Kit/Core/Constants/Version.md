---
type: module
path: "@root/src/Kit/Core/Constants/Version.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: SHALLOW
tags: [module, constants, core]
aliases: [Version, release-version]
---

# Version

> `@Kit.Core.Constants.Version`: the package release and the artifact format revision it writes.

## Purpose

Publishes three facts about the build: the release string, the revision of the native model artifact layout, and the Pudu language range the package targets. Nothing else in the package is allowed to hard-code these values. This is a leaf of the Constants tier and imports nothing.

## Interface

### Signatures

```pudu
export const VERSION: Str = "0.1.0"
export const ARTIFACT_REVISION: Int = 1
export const LANGUAGE: Str = ">=0.1.5 <0.2.0"
```

### Governance

- `VERSION` is the single source of the package release string.
- `ARTIFACT_REVISION` changes only when the byte layout of a model artifact changes. A release that leaves the layout alone keeps the revision.
- A reader of a model artifact compares the revision in the artifact header against `ARTIFACT_REVISION` and refuses a newer revision.
- `LANGUAGE` records the compiler range the package is built against. The module performs no check; the toolchain enforces the range.

### Linkage

- **Requires:** none.
- **Consumed by:** none inside the audited set. Artifact readers and the package manifest are expected consumers; their pages are outside this set.

## Algorithm

1. Read the constant at the point of use. The values are literals fixed at build time.
2. For artifact load, compare the header revision with `ARTIFACT_REVISION`.
3. If the header revision is greater, the reader refuses the artifact. The reader chooses the error category; `CorruptArtifact` is the category reserved for artifact faults.
4. If the header revision is equal, the reader proceeds to the layout checks owned by the artifact reader.

## Negative Logic (Prohibited Paths)

- Do NOT copy the version string into another module. Reference `VERSION`.
- Do NOT bump `ARTIFACT_REVISION` for a release that does not change the artifact layout; readers would refuse artifacts that are still valid.
- Do NOT read these values from the environment or a file at run time. They are compile-time facts.
- Do NOT add functions to this module. Derived values belong in the module that consumes them.

## Edge Cases

- A header revision lower than `ARTIFACT_REVISION` is not handled here. Older-revision policy belongs to the artifact reader.
- `LANGUAGE` is text. A malformed range is not detected by this module.

## Depth

DEPTH SHALLOW, deliberately. This is a constants leaf. Its value is the single point of truth: the deletion test fails only because consumers would then scatter literals. No behavior is hidden.

## Grill Log

- **Q:** Should the artifact revision track the package version?
  **A:** No. `ARTIFACT_REVISION` is a separate integer. _Rationale:_ layout changes are rarer than releases, so readers refuse only on a real layout change. _Rejected:_ reusing `VERSION` as the artifact revision, which would make every release refuse older artifacts. **RESOLVED**
- **Q:** Should the language range be checked when the package loads?
  **A:** No check in this module; the range is recorded as text for the manifest and enforced by the toolchain. _Rationale:_ this module has no capability to inspect the toolchain, and adding an unused parser creates code with no consumer. _Rejected:_ a range parser inside the package. **RESOLVED**
- **Q:** Which tier holds these constants?
  **A:** The Constants tier, the lowest. _Rationale:_ every other tier may import them without creating an upward edge. _Rejected:_ placing them in Types, which would force Constants consumers to import a higher tier. **RESOLVED**

## Variants

- Rejected: one record value holding release metadata. It would turn constants into a runtime value that every reader must import through a higher tier.

## Referenced by

None inside the audited set.
