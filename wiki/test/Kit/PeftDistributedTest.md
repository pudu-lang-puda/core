---
type: test
path: "@root/test/Kit/PeftDistributedTest.pudu"
tags: [test, peft, lora, qlora, distributed]
---

# PeftDistributedTest

Fact-record tests covering `Kit.Peft` (LoRA, QLoRA, merge/unmerge, adapter persistence) and `Kit.Distributed` (AllReduce, Broadcast, DataParallel, Column/Row TensorParallel parity, 1F1B pipeline schedules).

## Referenced by

- [[test/Kit/_MOC]]
