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

## Grill Log

- **Q:** Should `logMelSpectrogram` output `[nMels, frames]`?
  **A:** Yes, matching standard Conv1d audio encoder input layout `[C, T]`. _Rationale:_ zero-transpose handoff into audio encoders. _Rejected:_ `[frames, nMels]`. **RESOLVED**

## Referenced by

[[src/Kit/Tensor/_MOC]] · [[test/Kit/NumericTest]] · [[test/Kit/ArchTest]] · [[test/Kit/QualificationTest]]
