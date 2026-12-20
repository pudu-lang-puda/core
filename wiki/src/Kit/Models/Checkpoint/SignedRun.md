---
type: module
path: "@root/src/Kit/Models/Checkpoint/SignedRun.pudu"
fidelity: Active
subsystem: "[[Model infrastructure]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, models, checkpoint, crypto, ed25519, deep]
aliases: [SignedRun, Kit.Models.Checkpoint.SignedRun]
---

# SignedRun

> /** @Kit.Models.Checkpoint.SignedRun — canonical SHA-256 parameter-store digests and Ed25519-signed verifiable training transitions */

## Purpose

Provides deterministic SHA-256 digests over parameter stores (capturing every key, shape, and IEEE-754 `binary64` lane byte) and Ed25519-signed training transitions (`signTransition`, `verifyTransition`), enabling multi-worker handoffs where a single flipped bit in any weight or bias causes replay verification to reject the submission.

## Interface

### Signatures

```pudu
export type SignedTransition = { runId: Str, parentDigest: Str, resultDigest: Str, steps: Int, learningRate: Float64, signatureHex: Str }

export fn digestStore(store: &Store) -> Str
export fn signTransition(secretSeed: &Bytes, runId: Str, parentDigest: Str, resultStore: &Store, steps: Int, learningRate: Float64) -> Result[SignedTransition, KitError]
export fn verifyTransition(publicKey: &Bytes, transition: &SignedTransition, replayedStore: &Store) -> Bool
```

### Governance

- `digestStore` hashes every parameter name, shape, and raw `Lanes.toBytes` buffer in `store.order` via SHA-256, returning a 64-character lowercase hex digest.
- `verifyTransition` requires BOTH a valid Ed25519 signature over the canonical transition payload AND exact equality between `transition.resultDigest` and `digestStore(replayedStore)`.

### Linkage

- **Requires:** `Std.Bytes`, `Std.Crypto`, `Std.Json`, `Std.Lanes`, `Std.Order`, `Std.Show`, [[Error]], [[Store]], [[Tensor]]
- **Consumed by:** Multi-worker handoff verification and qualification suites

## Algorithm

1. `digestStore` concatenates UTF-8 parameter metadata (`name`, shape dimensions) and raw `Lanes.toBytes(&Tensors.lanes(&t))` into a canonical byte buffer and hashes it with `sha256Of`.
2. `signTransition` computes `resultDigest`, formats the canonical signing message, signs with `Crypto.ed25519Sign(secretSeed, &msg)`, and hex-encodes the 64-byte signature.
3. `verifyTransition` decodes the hex signature, checks `Crypto.ed25519Verify(publicKey, &msg, &sig)`, and confirms `digestStore(replayedStore) == transition.resultDigest`.

## Negative Logic (Prohibited Paths)

- Do NOT accept a valid Ed25519 signature when `replayedStore`'s SHA-256 digest differs from `transition.resultDigest`.
- Do NOT omit parameter names or shapes from the canonical digest.

## Edge Cases

- A single-bit flip in any bias or weight changes `digestStore` and causes `verifyTransition` to return `false`.

## Depth

DEPTH status DEEP. Closes the cryptographic provenance and deterministic replay gap for multi-worker training handoffs.

## Grill Log

- **Q:** Why hash raw `Lanes.toBytes` instead of formatted decimal strings?
  **A:** Hashing raw IEEE-754 `binary64` bytes guarantees sensitivity to every single bit (including signed zeros and least-significant mantissa bits) and avoids decimal formatting overhead. **Status:** RESOLVED

## Referenced by

[[Models]]
