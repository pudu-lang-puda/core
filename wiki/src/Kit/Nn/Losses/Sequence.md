---
type: module
path: "@root/src/Kit/Nn/Losses/Sequence.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, nn, losses, sequence, ctc]
aliases: [Sequence losses, Kit.Nn.Losses.Sequence]
---

# Sequence

> `@Kit.Nn.Losses.Sequence`: connectionist temporal classification loss built from recorded operations.

## Purpose

Computes CTC negative log-likelihood for a logits sequence `[T, C]` and an integer label sequence. The dynamic program runs in probability space on the extended blank-interleaved label states as a composition of recorded tensor operations, scaled per timestep by a detached constant so long sequences do not underflow while the gradient stays exact.

## Interface

### Signatures

```pudu
export fn ctc(tape: &Tape, logits: &Var, labels: &Array[Int], blank: Int) -> Result[(Tape, Var), KitError]
```

### Governance

- `logits` must have rank two `[T, C]` with positive extents; `blank` must lie in `0..C`; every label must lie in `0..C` and differ from `blank` (`InvalidArgument` otherwise).
- `T` must be at least `labels.length() + adjacent repeats`, the shortest alignment that can emit the label sequence; shorter sequences fail with `InvalidArgument`.
- Extended states alternate blank and labels: state `2i` is blank and `2i+1` is `labels[i]`. Allowed transitions are stay, step to the next state, and skip a blank to a distinct label.
- Each timestep gathers its logits row, computes log-softmax, gathers extended-state log-probabilities, exponentiates, multiplies by the transition matrix from the previous normalized alpha, and normalizes by a detached scalar sum; log scales accumulate as a constant offset. Loss is `-(log(final_mass) + total_log_scale)`.
- A vanishing forward probability fails with `InvalidArgument`.

### Linkage

- **Requires:** [[Tape]], [[Arith]], [[Structure]], [[Composite functions]], [[Join]], [[Reduce]], [[Tensor]], [[Create]], [[Error]], `Std.Math.Float`.
- **Consumed by:** sequence training loops and [[Kit.NnTest]].

## Algorithm

1. Validate shapes, blank and labels; build the extended label array of length `S = 2L + 1` and minimum step count `L + repeated adjacent labels`.
2. Build constant transition matrix `[S, S]`, initial mask `[1, S]` with states 0 and 1 active, and final mask `[1, S]` with states `S-1` and `S-2` active.
3. For each timestep `t`:
   - gather row `t` of logits, apply `logSoftmax` along axis 1, flatten to `[C, 1]`, gather extended-state rows, reshape `[1, S]`, exponentiate to emission probabilities;
   - multiply by the initial mask at `t = 0`, or by `alpha @ transitions` at later steps;
   - read the scalar sum of alpha values, fail when not positive, scale alpha by the reciprocal constant, and add the log of the scale to `logScale`.
4. Multiply final alpha by the final mask, sum to a scalar, take its log, negate, and shift by `-logScale`.
5. Answer the scalar loss variable.

## Negative Logic (Prohibited Paths)

- Do NOT detach alpha; the gradient must flow through every gathered emission and transition.
- Do NOT treat normalizing scales as differentiable; they are constants applied to keep probabilities in range.
- Do NOT allow the blank symbol among labels.
- Do NOT permit a sequence too short to emit its labels.

## Edge Cases

- Empty label sequence uses `S = 1`, initial and final mask at state 0, and loss equal to the negative sum of blank log-probabilities.
- Repeated adjacent labels require a blank between them in the transition graph; the skip transition is disabled when the target label equals the current label.
- A timestep whose total alpha sum is zero answers `InvalidArgument` instead of taking log of zero.

## Depth

DEPTH DEEP. Validation, extended-state construction, transition encoding, scaled recursion, and loss assembly live here. Deletion test: CTC would be reimplemented in sequence trainers with inconsistent alignment rules.

## Grill Log

- **Q:** Why implement CTC as recorded tensor operations instead of a custom backward rule? **A:** The DP is a sequence of recorded multiplies, gathers, and adds; gradients come from the tape automatically. _Rationale:_ no new op kind and second-order readiness. _Rejected:_ a hand-written forward-backward rule with a new op. **RESOLVED**
- **Q:** Why scale alpha every timestep? **A:** Product probabilities underflow for realistic lengths. _Rationale:_ dividing by a detached scalar and accumulating its log keeps values representable while gradients of the unnormalized likelihood stay exact up to a constant offset. _Rejected:_ unscaled recursion that yields zero probabilities quickly. **RESOLVED**

## Variants

- Rejected: log-space logsumexp recursion; matrix transitions through recorded matmul are simpler on the tape and scaling addresses precision.

## Referenced by

[[Kit.NnTest]] · [[src/Kit/Nn/_MOC|Nn]]
