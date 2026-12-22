---
type: moc
path: "@root/wiki/src/Kit/Random/_MOC.md"
subsystem: "[[Foundation]]"
tags: [moc, random]
---

# Random MOC

## Sources

- [[Stream]]: a seeded SplitMix64 value stream with uniform, normal, bounded-integer, batch, and fork draws, reproducible across releases.
- [[Sampling]]: exact Bernoulli, binomial, geometric, and Poisson draws from a stream, refusing a NaN or out-of-domain parameter.
- [[LowDiscrepancy]]: Sobol direction numbers for dimensions `0..15` and the coordinate of a point in the sequence.
