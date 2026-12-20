---
type: test
path: "@root/test/Kit/PretrainedQualificationTest.pudu"
fidelity: Active
subsystem: "[[Training]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [test, qualification, manifest, bert, mobilenet, linalg]
aliases: [PretrainedQualificationTest]
---

# PretrainedQualificationTest

Verifies pinned model manifests, license redistributability flags, parameter-mapping audits, numerical parity metrics and tolerance gates, BERT padding-mask invariance and encoder execution, MobileNetV2 4D NCHW preprocessing/Conv2D/BatchNorm2D/ReLU6/GlobalAvgPool2D, and differential matmul edge cases (non-associative cancellation, odd row pairs, finite domain guards).
