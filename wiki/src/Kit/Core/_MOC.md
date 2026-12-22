---
type: moc
path: "@root/wiki/src/Kit/Core/_MOC.md"
subsystem: "[[Foundation]]"
tags: [moc, core]
---

# Core MOC

Folders inside this unit are dependency tiers, lowest first: Functions, Constants, Errors, Validation, Types, Platform, Numeric. A module imports only its own tier or lower tiers. The DAG gate (findings DAG012 and DAG013) enforces this.

## Functions

- [[Callback]]: the shared function type aliases (`Callback`, `CallbackOf`, `Callback2`, `Thunk`, `Transform`, `Combine`, `Mapper`, `BiMapper`, `Reducer`, `Equality`, `Comparator`, `Pairwise`, `Predicate`, `Projection`, `KeyOf`, `Gate`, `TryThunk`, `TryMapper`, `TryBiMapper`, `TryTransform`, `TryProjection`, `TryPredicate`, `OptMapper`, `OptProjection`, `Opener`). Every signature names its function shape through these aliases, never inline.
- [[Combinators]]: reusable higher-order function builders, predicate algebra, callback chaining, and pure/fallible collection pipelines over [[Callback]].

## Constants

- [[Version]]: the release string, the artifact layout revision, and the language range.
- [[Limits]]: the element-count ceiling and the rank ceiling checked before any allocation.

## Errors

- [[Error]]: the closed set of failure kinds, their stable AI01xx to AI05xx codes, and the single error value.

## Validation

- [[Predicates]]: blank-text and inclusive-range predicates shared by every unit.
- [[Provider]]: `HasValidator`, generic `validate` and `validateOk`, explicit `run`, and type-level `FieldErrors`/`FieldResults` companions; the sole caller of `Validator.validate`.
- [[Rules]]: flat validator composition with `holds` and `failures` delegated to Provider `run`, and `enforce` converting refusals to invalid-argument errors at boundaries.

## Types

- [[DType]]: the closed set of element types, their widths, families, interchange names, and promotion order.
- [[Shape]]: extents, validation, row-major strides, broadcasting, and axis normalization.

## Platform

- [[Device]]: device families, their memory model, and the CPU device constant.
- [[Digest]]: the lowercase SHA-256 of a file, computed in process up to 16 MiB and by the host's digest program above that, so large files are never held whole.
- [[Files]]: the whole content of a file in one buffer, read with one sized request and joined without copies at a peak near the file size.
- [[Products]]: dense row-major matrix products by the operating system's own routine, answering nothing where the host lacks it or the counts do not match.

## Numeric

- [[Precision]]: rounding binary64 values onto each dtype's value set, with ties to even and overflow to infinity.
- [[Rounding]]: the same rounding applied to whole lanes at once, bit for bit equal to [[Precision]] for every dtype.
- [[Hash]]: `fnv64`, the 64-bit FNV-1a digest of a text's UTF-8 bytes, shared by the data checksums and the request routing. Not for security.
- [[ErrorFunction]]: the Gaussian error function `erf`, its complement `erfc`, and its inverse `erfinv` on binary64 scalars, shared by the tensor special functions and the encoder.
- [[Elementary]]: logarithms, `log1p`, `expm1`, `logAddExp`, `logit`, the inverse hyperbolic functions, and the remainders `fmod` and `remainder` on binary64 scalars, shared by the tensor kernels, losses, and distributions.
- [[Gamma]]: the logarithm of the absolute gamma function `logGamma` and the digamma function `digamma` on binary64 scalars, shared by the tensor special functions.
