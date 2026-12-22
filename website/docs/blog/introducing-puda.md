---
title: "Introducing PUDA: machine learning written in Pudu"
description: "Why we are writing a machine learning package in one language, what using it feels like, how fast it runs today, and what it cannot do yet."
date: "2026-12-21"
author: "PUDA Foundation"
category: "announcement"
---

Most machine learning code is split across two languages. The model and the training loop are written in one that is comfortable to read and change, while the arithmetic that does the heavy lifting sits in another that runs quickly. That split has worked well for the field. It has a price, though, and anyone who has spent an afternoon hunting a wrong gradient knows what it is. Sooner or later the stack trace leaves the code you wrote, and the code you need to read lives in a different language, behind a build you never ran yourself.

PUDA is our attempt to keep the whole path in one place. It is an open source package for numerical computing and machine learning, written in Pudu, a typed language whose programs can be run directly or compiled through C11 into a native executable. The tensor, the gradient tape, the optimizer, the tokenizer, and the loop that generates text are all ordinary Pudu modules in the same repository. A reader can start at a call that trains a model and follow the definitions downward until reaching the loop that multiplies two matrices. The one place the path leaves Pudu is the Apple GPU, which needs a small native library and shaders of its own.

## What is in the package

Everything rests on the [tensor](../api/tensor/), a strided array. A tensor can be transposed, sliced, or selected from without copying the numbers it holds. Above it sits [automatic differentiation](../api/autograd/). Each operation is recorded on a tape, and a backward pass walks that tape in reverse to produce gradients. The backward pass is itself recorded, so its result can be differentiated again. That is what a Hessian-vector product or a gradient penalty requires.

From there the package grows in the directions one would expect. There are [modules and losses](../api/nn/) for building networks, [optimizers](../api/optim/) that support parameter groups and schedules, [data loaders](../api/data/), and [tokenizers](../api/tokenizers/) that can be trained on your own text. The [training](../api/training/) unit adds gradient accumulation, early stopping, and resuming from a checkpoint. The [inference](../api/inference/) unit generates text with a key-value cache, so each new token costs one position of work instead of a pass over the whole prompt. [Fine-tuning](../api/peft/) with low-rank adapters is included as well.

We keep these parts apart on purpose. Each one declares which others it may import, and a check that runs with the tests reads every import in the source and rejects any that was not declared. The practical effect is that you can use the tokenizers without taking on the idea of a gradient, and you can read the tensor code without knowing how a training loop works.

## One example, from start to finish

The smallest problem that exercises the whole stack is fitting a straight line. We take four points from `y = 2x + 1`, start from random parameters, and ask gradient descent to recover the slope and the intercept. The most useful part of the program is the function that computes the loss and its gradients:

```pudu
/// The mean squared error of the model on (x, y), and its gradient for every parameter.
fn lossAndGradients(model: &Module, parameters: &Store, x: &Tensor, y: &Tensor) -> Result[(Float64, Store), KitError] {
  // A new tape for each step, with the parameters as its leaves.
  let (t0, bound) = Stores.bind(&Tape.empty(), parameters)
  let (t1, input) = Tape.constant(&t0, *x)
  let (t2, target) = Tape.constant(&t1, *y)

  // Forward pass.
  let start = Modules.begin(&t2, &bound, Modules.TRAINING, Streams.seeded(0))
  let (pass, prediction) = Modules.run(model, &start, &input)?
  let (t3, loss) = Regression.mse(&pass.tape, &prediction, &target)?

  // Backward pass.
  let (_, gradients) = Backward.backward(&t3, &loss)?

  Ok((Tensors.item(&loss.value)?, Stores.gradientsOf(&gradients, &bound, parameters)?))
}
```

Nothing in that function is hidden. The tape is a value that each operation accepts and returns, the parameters come in as an argument, and the gradients leave as part of the result. The question marks pass an error back to the caller, so a shape that does not fit stops the step where the problem occurred. The outer loop hands the gradients to an optimizer and repeats. Two hundred steps later the program prints this:

```text
epoch 0  loss 4.515211739169379
epoch 50  loss 9.816555174646413e-9
epoch 100  loss 3.4101962197617032e-15
epoch 150  loss 1.1846701917593645e-21
linear.weight = [2.000000000000013]
linear.bias = [0.9999999999999791]
```

The slope and the intercept come back to about fourteen digits, which is what one should expect from noiseless data in double precision. Run it again and the same digits appear, since random numbers come from a seeded stream that is passed along explicitly. The full listing is in the [training tutorial](../learn/training.md).

## When something does not fit

Much of the time spent on numerical code goes into finding out why it did not run, so we have tried to make failures informative. An operation that can fail returns a result, and the error describes what went wrong in terms of the values involved. Multiplying a 2 by 3 matrix by itself, for instance, reports `cannot multiply [2, 3] by [2, 3]`.

The same principle applies when the package is asked for something it cannot do. If no registered backend supports an operation for a given dtype, the default runtime says so. It does not quietly cast the tensor to another type so the call succeeds, because that would change your results without telling you.

Gradients get a check of their own. The package can compare the gradient it derived with one estimated by nudging every input up and down and measuring the change. For the sum of squares of a 2 by 2 matrix the two agree to within 1e-9. The [differentiation tutorial](../learn/differentiation.md) shows how to run the same test on a function of your own, and we recommend doing so before trusting any new operation.

## How fast it is today

We measured the package on an Apple M1 with 8 GB of memory, a modest machine and a useful one to measure ourselves against. Multiplying two 256 by 256 matrices takes 47 milliseconds when the program runs in the interpreter and 0.8 milliseconds when it is built natively. At 512 by 512 the CPU kernels take 4.4 milliseconds, and the GPU takes 0.63 milliseconds with the weights already resident in half precision, a ratio of about 7.

That ratio needs some context. On macOS the CPU kernels call the system's matrix routine, so the comparison is already with a tuned routine, and the gain comes mostly from the GPU and from the weights staying on the device. The GPU works in half precision. The cost of moving the weights to the device was paid beforehand, and with the weights sent on each call the GPU takes 4.5 milliseconds, no faster than the CPU. The largest difference between the two results was 6.9e-6. As a statement about this package on this machine, the number is accurate. It would be a mistake to read it as a comparison with anyone else's software.

We have also run pretrained models through the same path. SmolLM2-135M generates 8 to 9 tokens per second on that machine, and Qwen2.5-0.5B-Instruct about 4. Those are not speeds you would build a product on. What mattered to us at this stage was that the tokens were right. The [measurements](../learn/measurements.md) page records how closely the outputs agree, together with the commands needed to repeat every run.

## What is missing

There is no release yet. The version in the source is 0.1.0, the package installs from its repository, and its interfaces may still change. If you build on it now, expect to make adjustments later.

There is no support for NVIDIA GPUs. A backend for them would follow the structure of the Metal one, but it would have to be qualified on real hardware, and we do not have that hardware.

Memory is the limit you are most likely to notice. A tensor declared as 32-bit is rounded to 32-bit values, yet by default it is stored in 64-bit lanes. We chose this so that one set of kernels could be written and verified before we multiplied the work by the number of storage formats. The arithmetic stays correct, but the storage uses more memory than it needs. Compact storage exists for the cases where that matters most. Making it the ordinary case is still work to do.

The distributed unit has a similar status. Replicas and the tensor and pipeline schedules run inside one process. Collectives between processes run over sockets on one machine, and they give the same bits as the in-process collectives. Nothing is qualified across several machines. The [limitations](../learn/limitations.md) page keeps the full list, and we would rather you read it before you start than find out halfway through a project.

## Where to go from here

If you would like to try it, [Get started](../learn/get-started.md) takes you from an empty folder to a running program. The tutorials on [tensors](../learn/tensors.md), [differentiation](../learn/differentiation.md), and [training](../learn/training.md) build on one another in that order. Every program printed in them was run before it was published, and the output shown is the output it produced.

If you would like to help, the most valuable thing right now is a report of something that broke, with the command you ran and what you saw. The [community](../community/index.md) page explains where to send it and how to propose a change. The design records are public too, so you can read why a decision was made and tell us if the reason no longer holds.
