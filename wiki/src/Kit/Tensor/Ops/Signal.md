---
type: module
path: "@root/src/Kit/Tensor/Ops/Signal.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, signal, fft, audio]
aliases: [Signal, FFT, Spectrogram]
---

# Signal

> `@Kit.Tensor.Ops.Signal`: FFT/IFFT, window functions, STFT, mel filterbanks, and log-mel spectrograms.

## Purpose

Provides native spectral and signal processing primitives over 1D/2D tensors: Hann and Hamming windows, radix-2 Cooley-Tukey FFT (with exact DFT fallback for non-power-of-two lengths), inverse FFT, power spectrum, short-time Fourier transform (STFT), triangular mel filterbanks, and log-mel spectrograms for audio models.

## Interface

- `WindowKind` (`Hann`, `Hamming`) (`derives Show, Ord, Encode, Decode`), `ComplexPair`.
- `window`, `fft`, `rfft`, `ifft`, `powerSpectrum`, `stft`, `melFilterbank`, `logMelSpectrogram`.
- `window` is periodic: it is one period of its cosine, sampled at `i / length`, so shifted copies of the window add up to a constant.

## Grill Log

- **Q:** Should `logMelSpectrogram` output `[nMels, frames]`?
  **A:** Yes, matching standard Conv1d audio encoder input layout `[C, T]`. _Rationale:_ zero-transpose handoff into audio encoders. _Rejected:_ `[frames, nMels]`. **RESOLVED**
- **Q:** Why is the window periodic rather than symmetric?
  **A:** A periodic window of length `n` is one period of its cosine, sampled at `i / n`, so shifted copies of it add to a constant, which overlap-add reconstruction needs. The symmetric form divides by `n - 1` and does not have that property. _Rationale:_ constant overlap sums for the STFT. _Rejected:_ the symmetric form. **RESOLVED**

- **Q:** What happens to a NaN setting that reaches a range check on this page?
  **A:** It is refused. The changed checks are negated comparisons such as `!(fMin >= 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(fMin >= 0.0)`, `!(fMax > fMin)`. **RESOLVED**

## Referenced by

[[src/Kit/Tensor/_MOC]] · [[test/Kit/NumericTest]] · [[test/Kit/ArchTest]] · [[test/Kit/QualificationTest]] · [[test/Kit/LinearReferenceTest]] · [[test/Kit/UndefinedArgumentTest]]
