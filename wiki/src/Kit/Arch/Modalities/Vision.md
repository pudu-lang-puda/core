---
type: module
path: "@root/src/Kit/Arch/Modalities/Vision.pudu"
fidelity: Active
subsystem: "[[Architectures]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, arch, vision, resnet, mobilenet, vit]
---

# Vision

> `@Kit.Arch.Modalities.Vision`: ResNet residual blocks, MobileNetV2 inverted residual blocks, and ViT patch embedding encoder.

## Grill Log
- **Q:** How does `ViT` turn `[C, H, W]` images into patch tokens?
  **A:** Extracts non-overlapping `patchSize x patchSize` patches flattened to `[numPatches, C * P * P]` and projects through a linear patch embedding. _Rationale:_ exact ViT formulation. _Rejected:_ global average pooling only. **RESOLVED**

## Referenced by
[[test/Kit/ArchTest]]
