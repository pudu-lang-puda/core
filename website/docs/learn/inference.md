---
title: "Inference"
description: "Train and use a byte-level tokenizer, generate text with a key-value cache, and store weights as a Safetensors archive."
level: "intermediate"
---

# Inference

A language model reads and writes integers. [Kit.Tokenizers](../api/tokenizers/) maps text to those integers and back. [Kit.Inference](../api/inference/) generates new integers from a model, and [Kit.Models](../api/models/) and [Kit.Safetensors](../api/safetensors/) keep the weights.

## Tokenizers

Byte-pair encoding begins with single bytes and repeatedly merges the most frequent adjacent pair into a new token, until the vocabulary reaches the chosen size. Frequent words end up as single tokens, while rare ones remain in pieces.

```pudu
module TokenizerBasics

import Std.Io as Io
import Kit.Core.Errors.Error {KitError}
import Kit.Tokenizers.Models.Trainer as Trainer
import Kit.Tokenizers.Pipeline.Tokenizer {BatchOptions}
import Kit.Tokenizers.Pipeline.Tokenizer as Tokenizers
import Kit.Tokenizers.Text.Preprocess as Preprocess

const CORPUS: Array[Str] = [
  "the gradient of the loss",
  "the loss of the model",
  "a model of the gradient"
]

const VOCABULARY_SIZE: Int = 32

fn run() -> Result[Int, KitError] {
  // Training: merge the most frequent adjacent pair until the vocabulary is full.
  let vocabulary = Trainer.trainBpe(&CORPUS, VOCABULARY_SIZE)?
  let tokenizer = Tokenizers.create(vocabulary, [], Preprocess.ByteLevel)?

  // Encoding maps text to ids; decoding is its inverse.
  let options = BatchOptions{maxLength: 0, padToMax: false, truncate: false, addSpecialTokens: false}
  let text = "the gradient of the model"
  let encoded = Tokenizers.encode(&tokenizer, text, options)
  let decoded = Tokenizers.decode(&tokenizer, &encoded.ids, true)

  Io.writeLine("ids     " + encoded.ids.toText())
  Io.writeLine("tokens  " + encoded.ids.length().toText() + " for " + text.length().toText() + " characters")
  Io.writeLine("decoded " + decoded)

  Ok(0)
}

fn main() -> Int {
  match run() {
    case Ok(code) => code
    case Err(problem) => {
      Io.writeErrorLine(problem.message)
      1
    }
  }
}
```

```text
ids     [20, 18, 31, 28, 22, 23, 18, 12, 14, 30]
tokens  10 for 25 characters
decoded the gradient of the model
```

Decoding returns the original text. The corpus here has three lines. That is enough to show the merges and far too little for real use. The unit also provides WordPiece and Unigram models.

## Generation with a key-value cache

A causal model predicts the next token from all the tokens before it. Attention needs a key and a value for each earlier position, and these do not change as the text grows. `Kit.Inference.Engine.Generator` therefore computes them once, in a prefill pass over the prompt. Each later step processes only the newest position.

`GenerationConfig` sets how the next token is chosen: greedily, by sampling with a temperature, top-k, or top-p, or by beam search. It also sets the repetition penalty and the number of new tokens. The program `examples/MiniLlmTrainAndGenerate.pudu` in the repository trains a small model and then calls `Generator.generate` with the greedy defaults.

## Store weights

`Kit.Safetensors.Codec.Archive` lays out named tensors as the Safetensors format describes. A header records the dtype, the shape, and the offsets of each tensor, and the data follows. The reader checks the header before it uses it, and it refuses an archive whose offsets do not cover the data exactly.

```pudu
module WeightsRoundTrip

import Std.Io as Io
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float32}
import Kit.Random.Sources.Stream as Streams
import Kit.Safetensors.Codec.Archive as Archives
import Kit.Safetensors.Codec.Archive {NamedTensor}
import Kit.Safetensors.Format.Header {MetaPair}
import Kit.Tensor.Construct.Create as Create
import Kit.Tensor.Storage.Tensor as Tensors

fn run() -> Result[Int, KitError] {
  // W ~ N(0, 0.02^2), the usual initialization of an embedding matrix.
  let (_, weight) = Create.normal(&Streams.seeded(0), &[4, 8], 0.0, 0.02, Float32)?

  let archive = Archives.writeArchive(&[NamedTensor{name: "embedding.weight", tensor: weight}], &[MetaPair{key: "format", value: "pudu"}])?
  let restored = Archives.readArchive(&archive)?

  for entry in restored {
    let same = Tensors.values(&entry.tensor) == Tensors.values(&weight)

    Io.writeLine(entry.name + "  " + Tensors.describe(&entry.tensor) + "  identical: " + same.toText())
  }

  Ok(0)
}

fn main() -> Int {
  match run() {
    case Ok(code) => code
    case Err(problem) => {
      Io.writeErrorLine(problem.message)
      1
    }
  }
}
```

```text
embedding.weight  float32[4, 8] on cpu:0  identical: true
```

`Archives.saveFile` and `Archives.loadFile` keep an archive on disk. The file uses the standard binary layout: eight bytes of header size, the header, and then the data. Any reader of the format can open it. For saving and loading in your own project, see [Saving and loading weights](saving-models.md).

Training checkpoints, which also hold the optimizer state and the step, are in `Kit.Models.Checkpoint.State`. The program `examples/LoadAndGenerateFromDisk.pudu` saves both kinds of file, reloads them, and generates text.

## Where to go next

- [Backends](backends.md) explains how the same kernels run on the CPU or the Apple Silicon GPU.
- [Measurements](measurements.md) reports timings for generation on Apple Silicon.
