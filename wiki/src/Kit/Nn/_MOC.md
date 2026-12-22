---
type: moc
path: "@root/src/Kit/Nn"
tags: [moc, nn]
---

# Nn unit

The neural unit is layered in seven tiers, lowest first: Init, State, Losses, Modules, Layers, Attention, Recurrent. A module imports only from its own tier or a lower one. Parameters live in named stores; forward passes thread a pass value carrying tape, bound variables, parameter prefix, training flag, random stream, and pending buffer updates.

## Init

- [[Init/Schemes]]: seeded parameter initialization schemes in a const table.

## State

- [[State/Store]]: named parameter store with freezing, binding to tape leaves, gradient collection, load, merge, and upsert.

## Losses

- [[Losses/Regression]]: MSE, MAE, Huber.
- [[Losses/Classification]]: cross-entropy (soft targets and indices), binary cross-entropy, KL divergence.
- [[Losses/Sequence]]: scaled CTC negative log-likelihood.
- [[Losses/Metric]]: triplet and contrastive embedding losses.
- [[Losses/Recorded]]: tape-recorded losses whose values and slopes match their plain twins.
- [[Losses/Preference]]: preference losses over log-probabilities, with direct, identity, odds-ratio, contrastive, and unpaired prospect forms.

## Modules

- [[Modules/Kit]]: module record, pass/settings, lifecycle, evaluation, commit, run.
- [[Modules/Compose]]: prefixed and merged state, sequential and residual composition.
- [[Modules/PerSample]]: gradients of each sample of a batch, stacked per parameter, with each sample run alone.

## Layers

- [[Layers/Linear]]: dense affine layer.
- [[Layers/Embedding]]: row lookup table for integer index tensors.
- [[Layers/Patches]]: im2col and pooling index geometry for convolution and pooling.
- [[Layers/Conv]]: one, two, and three dimensional convolutions.
- [[Layers/Pool]]: max and average pooling.
- [[Layers/Activation]]: stateless activation modules.
- [[Layers/Dropout]]: inverted dropout with stream-threaded masks.
- [[Layers/Norm]]: layer, RMS, group, and batch normalization.
- [[Layers/Resample]]: linear resizing, affine grids, and grid sampling under one alignment rule.

## Attention

- [[Attention/Attention]]: multi-head attention and pre-norm transformer block.
- [[Attention/Masks]]: causal and padding visibility rules, and masked scaled dot-product attention.

## Recurrent

- [[Recurrent/Recurrent]]: LSTM and GRU sequence modules.
- [[Recurrent/Stack]]: stacked and bidirectional LSTM and GRU layers.
