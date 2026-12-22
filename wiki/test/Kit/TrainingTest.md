---
type: test
path: "@root/test/Kit/TrainingTest.pudu"
tags: [test, training]
---

# TrainingTest

Fact-record tests covering `Kit.Training` (`Trainer.fit`, `GradScaler`, early stopping, and evaluation metrics).

## Mixed precision

The mixed precision scenario runs 8 epochs with `mixedPrecision` on and takes 4 optimizer steps. The scaled gradients of the first four epochs exceed half precision, so each skipped epoch halves the loss scale from 65536 to 4096.

## Referenced by

- [[test/Kit/_MOC]]
