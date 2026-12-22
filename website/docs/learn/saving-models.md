---
title: "Saving and loading weights"
description: "Write a model's named parameters to a Safetensors file, read them back into a fresh model, check that the names and shapes match, and account for the bytes of the file."
level: "intermediate"
---

# Saving and loading weights

A trained model is a set of named tensors. Saving the model means writing those tensors, with their names, shapes, and dtypes, to a file. Loading means reading the file and placing each tensor under the same name in a model of the same shape. The file format is Safetensors, which keeps a header of names and shapes separate from the raw numbers. The file layout is in the [safetensors unit](../api/safetensors/), and the parameter store is in the [neural network unit](../api/nn/).

## The mathematics

A file of this kind begins with eight bytes that give the size of its header. The header follows. It lists, for each tensor, its name, its dtype, its shape, and the first and last byte of its data, counted from the start of the data section. Last comes the data itself, the tensors' numbers laid end to end.

For a tensor with `c` elements stored as `b` bytes each, the data takes `c * b` bytes. The file size is eight bytes, plus the header, plus the data. For float32 weights, `b` is four.

Loading is safe only when each name in the file matches a parameter of the model and each shape matches too. Otherwise the numbers would be placed in the wrong weights, and the model would give wrong answers without any error.

## The program

The program builds a network with four inputs, eight hidden units with a ReLU activation, and two outputs. It writes each of its four parameters to a file called `network.safetensors`, then reads the file into an empty store. It builds a second network with different initial weights, loads the stored values into it, and checks that each loaded tensor equals the original. Then it removes the file.

```pudu
module SaveAndLoad

import Std.Io as Io
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float32}
import Kit.Nn.Layers.Activation as Activation
import Kit.Nn.Layers.Linear as Linear
import Kit.Nn.Modules.Compose as Compose
import Kit.Nn.Modules.Module as Modules
import Kit.Nn.State.Store as Stores
import Kit.Random.Sources.Stream as Streams
import Kit.Safetensors.Codec.Archive as Archives
import Kit.Safetensors.Codec.Archive {NamedTensor}
import Kit.Tensor.Storage.Tensor as Tensors

const PATH: Str = "network.safetensors"

fn run() -> Result[Int, KitError] {
  let (s1, hidden) = Linear.create(&Streams.seeded(0), "hidden", 4, 8, true, Float32)?
  let (_, output) = Linear.create(&s1, "output", 8, 2, true, Float32)?
  let model = Compose.sequential("network", &[hidden, Activation.relu("relu"), output])?
  let parameters = Modules.assemble(&model)

  // One entry for each parameter, under its own name.
  var entries: Array[NamedTensor] = []

  for name in Stores.names(&parameters) { entries = entries.push(NamedTensor{name: name, tensor: Stores.get(&parameters, name)?}) }

  let written = Archives.saveFile(PATH, &Archives.writeArchive(&entries, &[])?)?

  Io.writeLine("wrote " + written.toText() + " bytes")

  // Read the file into an empty store, then load it over a model that started elsewhere.
  var stored = Stores.empty()

  for entry in Archives.readArchive(&Archives.loadFile(PATH)?)? { stored = Stores.insert(&stored, entry.name, entry.tensor)? }

  let (s2, otherHidden) = Linear.create(&Streams.seeded(9), "hidden", 4, 8, true, Float32)?
  let (_, otherOutput) = Linear.create(&s2, "output", 8, 2, true, Float32)?
  let fresh = Modules.assemble(&Compose.sequential("network", &[otherHidden, Activation.relu("relu"), otherOutput])?)
  let loaded = Stores.load(&fresh, &stored)?

  for name in Stores.names(&loaded) {
    let tensor = Stores.get(&loaded, name)?

    Io.writeLine(name + "  " + tensor.shape.toText() + "  restored: " + (Tensors.values(&tensor) == Tensors.values(&Stores.get(&parameters, name)?)).toText())
  }

  let _ = Io.remove(PATH)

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

Expected output:

```text
wrote 552 bytes
network.hidden.weight  [4, 8]  restored: true
network.hidden.bias  [8]  restored: true
network.output.weight  [8, 2]  restored: true
network.output.bias  [2]  restored: true
```

## What the output shows

The first line gives the file size, `552` bytes. The data section can be counted from the shapes. The hidden weight has four by eight, which is `32` float32 values, or `128` bytes. The hidden bias has eight values, `32` bytes. The output weight has eight by two, which is `16` values, or `64` bytes. The output bias has two values, `8` bytes. The data totals `232` bytes. The remaining `320` bytes are the eight that give the header size and the header itself, which records the names, dtypes, shapes, and offsets of the tensors.

The four lines after that name the parameters, in the order they were stored. Each carries its shape, and each reads `restored: true`. The loaded tensors equal the originals value for value, which confirms that the bytes survived the round trip.

The loading step is the one that protects the model. The store refuses a name that the model does not have, and it refuses a tensor whose shape differs from the parameter it would replace. A file from a model with a different width therefore fails with an error, and the call returns no store at all. The check covers the names that the file holds. A parameter that is missing from the file keeps the value it had, so compare the two lists of names when a file must be complete.

## Use it in your project

Collect the parameters of a model with `Modules.assemble`, then list their names with `Stores.names` and read each with `Stores.get`. Build the entries as `NamedTensor` records, write them with `Archives.writeArchive`, and save the bytes with `Archives.saveFile`. To load, read the file with `Archives.loadFile`, parse it with `Archives.readArchive`, and insert the entries into a store. Finally, call `Stores.load` with the target model's store. It checks names and shapes as described above.

Save the model after training, and keep the file with the code that produced it. A file alone does not record the architecture, so the same layer names and shapes must be rebuilt before the file can be loaded.

## Exercises

1. Predict the file size of a network with four inputs, eight hidden units, and two outputs, if its weights were float64 instead of float32. The data would double, so compute the new total from the `320` bytes that are not data.
2. A model with six hidden units instead of eight is loaded from this file. Predict whether `Stores.load` accepts the file, and name the check that decides it.
3. Using the byte counts in the output section, compute the share of the file taken by the data.

## Where to go next

- [The training loop](trainer.md) produces the trained weights that this tutorial saves.
- [Choosing a model by cross-validation](model-selection.md) explains how to choose which model to save.
- [Low-rank adapters](low-rank-adapters.md) stores only a small set of extra weights.
- [Quantized weights](quantization.md) shows how a stored weight can be compressed.
- The [safetensors unit](../api/safetensors/) lists the archive functions and the header rules.
