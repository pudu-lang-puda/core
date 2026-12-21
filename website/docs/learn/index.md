---
title: "Guides"
description: "Guides to the PUDA core package covering tensors, differentiation, training, inference, backends, and how the package is built."
---

# Guides

Work through the guides in sequence to learn the core package, or select a single guide by its topic.

## Start here

| Guide | What it covers |
| --- | --- |
| [Get started](get-started.md) | Install the core package, multiply two matrices, and build the program as a native executable. |
| [Tensors](tensors.md) | Create tensors, combine them elementwise and by matrix product, read them through views, and handle shapes that do not fit. |
| [Differentiation](differentiation.md) | Compute gradients on a tape, differentiate a second time, and check a gradient against central differences. |
| [Training](training.md) | Fit a linear model by gradient descent with a module, a loss, and an optimizer, then find the parts a larger model needs. |
| [Inference](inference.md) | Train and use a byte-level tokenizer, generate text with a key-value cache, and store weights as a Safetensors archive. |

## Go further

| Guide | What it covers |
| --- | --- |
| [Backends](backends.md) | The CPU backend, the Metal and Accelerate backend, how to build the native library, and the mode order with fallback. |
| [Measurements](measurements.md) | The published benchmark table for the Apple Silicon backend and the CPU baseline, with its conditions and how to reproduce it. |
| [Architecture](architecture.md) | How the package is divided into units, which units may use which, and how the dependency check keeps it that way. |
| [Limitations](limitations.md) | The scope of the package and its known limitations, as stated in the README. |
